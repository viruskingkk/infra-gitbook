# 資料庫選型：OLTP、OLAP、Replication

> **學習目標：** 依交易、查詢與持久化需求選擇。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

PostgreSQL/MySQL 側重交易；TiDB 為分散式 SQL；ClickHouse/Doris 為分析型；SQLite 是嵌入式檔案型資料庫。各產品功能有重疊，需按 workload 選型。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Application"]
  N1["OLTP"]
  N2["CDC / ETL"]
  N3["OLAP"]
  N4["BI"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

先準備同一份小型測試資料，定義讀寫比例、交易隔離、查詢 SLA、吞吐及 RPO/RTO。從官方 quickstart 建立單機 Lab。

### 操作指令／查詢範例

```sql
EXPLAIN SELECT * FROM orders WHERE id = 1;
```

## 4. 怎麼知道成功？

確認 SQL dialect、索引、交易與資料型別差異。先建表與測試資料再執行 EXPLAIN。

## 5. Kubernetes／容器部署方法

OLTP 與 OLAP 通常用不同 storage、resource 和拓撲；SQLite 一般由應用掛載 volume，不以獨立 DB Service 提供。

## 6. 維護、調校與排障

使用查詢計畫、延遲、連線數、IOPS、容量與備份還原驗證，避免盲目調大所有 buffer。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.postgresql.org/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
