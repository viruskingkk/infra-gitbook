# Docker Compose 多服務環境

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Docker Compose | Docker Compose | 以 YAML 描述單機多容器服務。 | Web、DB 與 network 一起啟動。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Digest | Content digest | 內容雜湊；用來辨識特定 artifact 內容。 | sha256 比可變 tag 更適合固定版本。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| PVC | PersistentVolumeClaim | 持久卷申請；工作負載提出的儲存需求。 | 由 StorageClass 或既有 PV 提供。 |
| readiness | Readiness probe | 就緒探測；判定 Pod 是否應接受一般 Service 流量。 | 啟動完成才進入後端。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 使用 YAML 管理服務、網路、資料卷。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Compose 適合本機與單機 Lab，會建立服務名稱 DNS。depends_on 不等同服務已可用，需 healthcheck 或應用重試。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["compose.yaml"]
  N1["Network"]
  N2["Web + DB"]
  N3["Health check"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

將 PostgreSQL 或 Web Lab 的 YAML 存成 compose.yaml，在獨立資料夾執行。先使用 docker compose config -q 驗證，不將 .env 提交。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose ps
docker compose logs --tail 50
docker compose stop
```

## 4. 怎麼知道成功？

所有預期服務運行，驗證實際功能及持久化。docker compose down -v 會刪資料，不作為一般停止方式。

## 5. Kubernetes／容器部署方法

Compose 與 Kubernetes 的資源模型不同；需重寫 readiness、Service、Secret、PVC，而非假設自動轉換可直接上線。

## 6. 維護、調校與排障

限制 published ports、固定 image tag/digest、備份 volume；不要將明文 secret 輸出至 pipeline log。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.docker.com/compose/gettingstarted/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
