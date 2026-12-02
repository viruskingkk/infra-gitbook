# Redis：Cache、TTL、Persistence 與 HA

> **學習目標：** 快速 Key-Value、Cache、Session 與資料結構。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Redis 支援 string、hash、list、set、sorted set 等。Cache 與持久化用途不同，eviction、TTL、資料耐久性必須先定義。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Application"]
  N1["Redis"]
  N2["RDB / AOF"]
  N3["Replica"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 Redis Compose Lab，密碼由 LAB_PASSWORD 注入。不要公開 6379。

**完整可複製練習配置：** [開啟 Lab](../19-labs/redis.md)。

### 操作指令／查詢範例

```bash
docker compose exec cache redis-cli --askpass
# 登入後： PING / SET demo hello EX 60 / GET demo / TTL demo / INFO memory
```

## 4. 怎麼知道成功？

確認 PONG、資料可讀、TTL 遞減；檢查 persistence 及復原。

## 5. Kubernetes／容器部署方法

使用維護中的 Redis Operator/chart 或託管服務，配置 ACL/TLS、PVC、replication 及 Sentinel/Cluster 模式（按需求）。

## 6. 維護、調校與排障

觀察 used_memory、maxmemory、evicted_keys、latency、replication lag、AOF rewrite；正式避免 KEYS *，改用 SCAN 分批。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://redis.io/docs/latest/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
