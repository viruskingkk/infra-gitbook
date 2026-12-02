# PostgreSQL Compose Lab

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| MVCC | Multi-Version Concurrency Control | 多版本並行控制；用資料版本支援並行交易。 | 讀取與寫入的可見性依隔離等級。 |
| Index | Database index | 索引；加快特定查詢的資料結構。 | 同時增加寫入與儲存成本。 |
| WAL | Write-Ahead Log | 預寫式日誌；先記錄變更再更新資料頁等結構。 | PostgreSQL 恢復及 streaming replication；SQLite 也有自己的 WAL。 |
| Docker Compose | Docker Compose | 以 YAML 描述單機多容器服務。 | Web、DB 與 network 一起啟動。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Digest | Content digest | 內容雜湊；用來辨識特定 artifact 內容。 | sha256 比可變 tag 更適合固定版本。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| Operator | Kubernetes Operator | 以控制器封裝應用維運知識的部署模式。 | 自動管理 DB 拓撲，仍需驗收。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


**目標：** 在個人電腦或隔離 VM 以 Docker Compose 啟動單機學習服務。對外 port：5432（僅綁 127.0.0.1）。

## 準備

安裝 Docker Engine/Desktop 與 Compose plugin，確認磁碟及 RAM。每個 Lab 使用獨立資料夾，一次只開一個相同 port 的服務。版本為示例系列、非最新保證，請核對 image availability、安全更新及 CPU 架構後再使用。正式環境固定 digest。

## 1. 建立配置

將下列內容存為 compose.yaml。若使用 LAB_PASSWORD 或 LAB_APP_PASSWORD，在本機 shell 設定各自的隨機密碼，例如 Bash：`export LAB_PASSWORD=$(openssl rand -hex 24)`、`export LAB_APP_PASSWORD=$(openssl rand -hex 24)`。不要公開密碼、env 或 `docker compose config` 完整輸出。

```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: lab
      POSTGRES_PASSWORD: ${LAB_PASSWORD:?Set LAB_PASSWORD}
      POSTGRES_DB: lab
    ports:
      - "127.0.0.1:5432:5432"
    volumes:
      - db-data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U lab -d lab"]
      interval: 5s
      timeout: 3s
      retries: 12
volumes:
  db-data:

```

## 2. 啟動與驗證

```bash
docker compose config -q
docker compose up -d
docker compose ps
docker compose logs --tail 30
docker compose exec db psql -U lab -d lab -c 'SELECT 1;'
```

服務可能需等待初始化。若未就緒，先檢查容器日誌、資源、port 及設定，再重試。不要用無條件重啟代替排障。

## 3. 日常與停止

```bash
docker compose ps
docker compose logs --tail 50 db
docker compose stop
docker compose start
```

`docker compose down` 移除容器及預設網路但通常保留 named volumes；`docker compose down -v` 會移除資料卷，只能在確認是可刪 Lab 資料時使用。資料服務先備份還原驗證；Redis/Valkey 範例的環境變數及程序參數不是正式 secret 管理方式。

## 4. 正式環境差異

單節點 Lab 不具 HA。正式部署須設計認證、TLS、網路隔離、容量、備份、告警、故障切換、版本升級及測試；K8s 請參考各產品文章的 Operator/chart 路徑。

**驗證狀態：** 文件範例，尚未在本次工作啟動實際容器。
