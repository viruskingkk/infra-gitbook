# Docker Compose 多服務環境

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
