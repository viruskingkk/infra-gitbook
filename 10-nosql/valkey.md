# Valkey：開源 Key-Value、Cache 與維護

> **學習目標：** Redis 相容生態的記憶體資料存放。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Valkey 是獨立發展的開源 Key-Value store；客戶端與 Redis 協定大致相容，版本特性、模組及配置仍須驗證。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["Valkey"]
  N2["Persistence"]
  N3["Replica"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 Valkey Compose Lab；設定密碼並限制 localhost。

**完整可複製練習配置：** [開啟 Lab](../19-labs/valkey.md)。

### 操作指令／查詢範例

```bash
docker compose exec cache valkey-cli --askpass
# PING / SET demo hello EX 60 / GET demo / INFO memory
```

## 4. 怎麼知道成功？

確認 PONG、讀寫及 TTL；比較客戶端功能與目標版本支援。

## 5. Kubernetes／容器部署方法

依 Valkey 官方或維護中的部署方案選擇 Standalone/Replication/Cluster，驗證故障切換與客戶端重連。

## 6. 維護、調校與排障

檢查 maxmemory-policy、persistence、replication backlog、連線與延遲；升級前備份並驗證 Redis 遷移相容性。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://valkey.io/topics/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
