# Drone CI：Pipeline、Runner 與 Git 整合

> **學習目標：** 容器式 CI job 與 webhook。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Drone Server 接收 webhook 並排程，Runner 執行 pipeline。版本、授權及 Git provider 整合需核對。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Git provider webhook"]
  N1["Drone Server"]
  N2["Runner"]
  N3["Steps"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依 Drone 官方 server/runner 文件配置 OAuth app、RPC secret、server host/proto、TLS；使用獨立 Lab repo。

**完整可複製練習配置：** [開啟 Lab](../19-labs/ci-iac.md)。

### 操作指令／查詢範例

```bash
docker compose ps
docker compose logs --tail 50
# .drone.yml 示例見下方 CI Lab
```

## 4. 怎麼知道成功？

確認 webhook 到達、repo activated、runner online；測試 pipeline status。

## 5. Kubernetes／容器部署方法

使用支援的 Kubernetes runner 或維護部署方式，限定 namespace/service account；避免高權限 docker socket。

## 6. 維護、調校與排障

secret 管理、trusted repository、runner capacity、cache 與並行度；不允許任意未授權 privileged pipeline。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.drone.io/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
