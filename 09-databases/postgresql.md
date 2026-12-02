# PostgreSQL：安裝、SQL、備份與調校

> **學習目標：** 關聯式交易、WAL、主從與邏輯複寫。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

PostgreSQL 支援 ACID、MVCC、SQL、索引及 WAL。主從複寫可為非同步或同步，需依一致性與延遲選擇。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["PostgreSQL"]
  N2["WAL"]
  N3["Replica"]
  N4["Backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方連結的 PostgreSQL Compose Lab（localhost、密碼由環境變數提供）。執行 docker compose up -d 後用 psql 連線。

**完整可複製練習配置：** [開啟 Lab](../19-labs/postgresql.md)。

### 操作指令／查詢範例

```bash
docker compose exec db psql -U lab -d lab -c 'SELECT version();'
docker compose exec db psql -U lab -d lab -c 'SELECT datname, numbackends FROM pg_stat_database;'
docker compose exec -T db pg_dump -U lab -d lab -Fc > lab.dump
```

## 4. 怎麼知道成功？

另建空白測試 DB 使用 pg_restore 驗證，檢查資料行數與業務條件。

## 5. Kubernetes／容器部署方法

使用 CloudNativePG 等適用 Operator 管理 replication/backup，依對應版本安裝文件。不要把 PostgreSQL Deployment replicas 設為多副本當成 HA。

## 6. 維護、調校與排障

觀察 pg_stat_activity、locks、autovacuum、WAL、replication lag；shared_buffers、work_mem、max_connections 依 workload 與 RAM 設定。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.postgresql.org/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
