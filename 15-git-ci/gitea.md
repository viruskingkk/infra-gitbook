# Gitea：輕量 Git Server、Actions 與備份

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| Runner | Runner | 執行 CI jobs 的程式或執行環境。 | GitLab Runner、GitHub Actions runner。 |
| PR | Pull Request | 拉取請求；提出變更供審核及合併。 | GitHub PR。 |
| Docker Compose | Docker Compose | 以 YAML 描述單機多容器服務。 | Web、DB 與 network 一起啟動。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 自建 Git 平台。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Gitea 提供 Git repo、PR、issue 等功能。Gitea Actions runner 為獨立服務，不能假設所有 GitHub Actions 都相容。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Developer"]
  N1["Gitea"]
  N2["DB / Repo storage"]
  N3["Runner"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方 Docker Compose 安裝，選擇固定版本、SQLite 或支援外部 DB、掛載 /data，限制 localhost/內網。完成初次設定後鎖定註冊。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose logs --tail 50
```

## 4. 怎麼知道成功？

建立測試 repo、push、clone、PR；驗證 backup/restore。

## 5. Kubernetes／容器部署方法

採維護中的 chart，規劃 repo storage、DB、Ingress/TLS、runner；runner 與 server 信任隔離。

## 6. 維護、調校與排障

檢查 repo growth、LFS、DB latency、backup、SSH/HTTP auth、runner 資源及 token。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.gitea.com/installation/install-with-docker)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
