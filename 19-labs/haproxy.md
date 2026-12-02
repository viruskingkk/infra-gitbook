# HAProxy 雙後端 Compose Lab

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| HAProxy | HAProxy | 支援 TCP/HTTP 的負載平衡及反向代理工具。 | 轉送至兩個後端並執行健康檢查。 |
| Health Check | Health check | 定期確認後端是否可服務。 | 失敗時停止將新流量送往該後端。 |
| Backend | Backend | 提供實際服務的後端群組。 | HAProxy frontend 接受流量、backend 指向服務。 |
| Docker Compose | Docker Compose | 以 YAML 描述單機多容器服務。 | Web、DB 與 network 一起啟動。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Digest | Content digest | 內容雜湊；用來辨識特定 artifact 內容。 | sha256 比可變 tag 更適合固定版本。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| Operator | Kubernetes Operator | 以控制器封裝應用維運知識的部署模式。 | 自動管理 DB 拓撲，仍需驗收。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


**目標：** 在個人電腦或隔離 VM 以 Docker Compose 啟動單機學習服務。對外 port：8080（僅綁 127.0.0.1）。

## 準備

安裝 Docker Engine/Desktop 與 Compose plugin，確認磁碟及 RAM。每個 Lab 使用獨立資料夾，一次只開一個相同 port 的服務。版本為示例系列、非最新保證，請核對 image availability、安全更新及 CPU 架構後再使用。正式環境固定 digest。

## 1. 建立配置

將下列內容存為 compose.yaml。若使用 LAB_PASSWORD 或 LAB_APP_PASSWORD，在本機 shell 設定各自的隨機密碼，例如 Bash：`export LAB_PASSWORD=$(openssl rand -hex 24)`、`export LAB_APP_PASSWORD=$(openssl rand -hex 24)`。不要公開密碼、env 或 `docker compose config` 完整輸出。

```yaml
services:
  proxy:
    image: haproxy:3.2-alpine
    ports:
      - "127.0.0.1:8080:8080"
    volumes:
      - ./haproxy.cfg:/usr/local/etc/haproxy/haproxy.cfg:ro
    depends_on:
      - web-a
      - web-b
  web-a:
    image: nginx:1.28-alpine
  web-b:
    image: nginx:1.28-alpine

```

### haproxy.cfg

```text
global
    log stdout format raw local0
defaults
    log global
    mode http
    timeout connect 5s
    timeout client 30s
    timeout server 30s
frontend http_in
    bind *:8080
    default_backend web
backend web
    balance roundrobin
    option httpchk GET /
    server a web-a:80 check
    server b web-b:80 check

```

## 2. 啟動與驗證

```bash
docker compose config -q
docker compose up -d
docker compose ps
docker compose logs --tail 30
docker compose exec proxy haproxy -c -f /usr/local/etc/haproxy/haproxy.cfg
curl -I http://127.0.0.1:8080
```

服務可能需等待初始化。若未就緒，先檢查容器日誌、資源、port 及設定，再重試。不要用無條件重啟代替排障。

## 3. 日常與停止

```bash
docker compose ps
docker compose logs --tail 50 proxy
docker compose stop
docker compose start
```

`docker compose down` 移除容器及預設網路但通常保留 named volumes；`docker compose down -v` 會移除資料卷，只能在確認是可刪 Lab 資料時使用。資料服務先備份還原驗證；Redis/Valkey 範例的環境變數及程序參數不是正式 secret 管理方式。

## 4. 正式環境差異

單節點 Lab 不具 HA。正式部署須設計認證、TLS、網路隔離、容量、備份、告警、故障切換、版本升級及測試；K8s 請參考各產品文章的 Operator/chart 路徑。

**驗證狀態：** 文件範例，尚未在本次工作啟動實際容器。
