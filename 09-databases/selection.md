# 資料庫選型：OLTP、OLAP、Replication

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| OLTP | Online Transaction Processing | 線上交易處理；偏大量短交易及一致性。 | 訂單、付款。 |
| OLAP | Online Analytical Processing | 線上分析處理；偏大量資料掃描與聚合。 | 報表及日誌分析。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| EXPLAIN | EXPLAIN | 顯示查詢執行計畫的 SQL 指令。 | EXPLAIN ANALYZE 可能真的執行查詢。 |
| RTO | Recovery Time Objective | 復原時間目標；服務允許中斷多久。 | 例如希望 15 分鐘內恢復，並非實測結果。 |
| RPO | Recovery Point Objective | 復原點目標；可接受回復點與故障時間的差距。 | 5 分鐘 RPO 代表可接受至多約 5 分鐘的資料遺失窗口。 |
| SLA | Service Level Agreement | 服務水準協議；與客戶約定的承諾及條件。 | 違約可能有補償，依合約。 |
| IOPS | Input/Output Operations per Second | 每秒 I/O 操作數；衡量儲存工作量。 | 需搭配區塊大小及延遲。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
