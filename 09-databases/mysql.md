# MySQL：InnoDB、SQL、Replication 與維護

> **學習目標：** 常見 OLTP 交易與主從同步。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

InnoDB 支援交易與 MVCC；binlog 支援複寫與時間點還原。read replica 可能有延遲，不能保證讀到剛寫入的資料。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["InnoDB"]
  N2["Binlog"]
  N3["Replica"]
  N4["Backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 MySQL Compose Lab。設定 LAB_PASSWORD，再用 compose 啟動；登入時使用 -p 提示輸入，不把密碼放命令列。

**完整可複製練習配置：** [開啟 Lab](../19-labs/mysql.md)。

### 操作指令／查詢範例

```bash
docker compose exec db mysql -ulab -p lab
docker compose exec db mysql -uroot -p -e 'SHOW GLOBAL STATUS LIKE "Threads_connected";'
```

## 4. 怎麼知道成功？

登入後 SELECT VERSION();；MySQL 8.x 複寫環境可用 SHOW REPLICA STATUS 檢查狀態。Lab 無複寫時不會有 replica 資訊。

## 5. Kubernetes／容器部署方法

評估官方 MySQL Operator/InnoDB Cluster 或託管服務；PVC、備份、寫入路由與 failover 需實際驗證。

## 6. 維護、調校與排障

用 EXPLAIN、slow query log、performance_schema；innodb_buffer_pool_size、max_connections、binlog retention 依資源與 PITR 需求調整。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://dev.mysql.com/doc/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
