# ClickHouse / Apache Doris 日誌分析

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| Compaction | Compaction | 整理及合併儲存資料的過程。 | Doris/LSM 類系統降低碎片等成本。 |
| MPP | Massively Parallel Processing | 大規模平行處理；多節點分工執行查詢。 | Doris 分散式分析。 |
| OLAP | Online Analytical Processing | 線上分析處理；偏大量資料掃描與聚合。 | 報表及日誌分析。 |
| MergeTree | MergeTree | ClickHouse 儲存引擎家族；以資料 part 合併等機制支援分析。 | ORDER BY 決定排序鍵。 |
| Schema | Database schema | 資料庫結構；表、欄位、索引等定義。 | 版本發布需驗證 schema 相容性。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。



> **學習目標：** SQL 聚合、批次匯入與保留。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

列式或 MPP 分析資料庫適合大量結構化日誌聚合。它們不是所有全文搜尋場景的直接替代品。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Collector"]
  N1["Buffer"]
  N2["ClickHouse / Doris"]
  N3["SQL / BI"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

完成 ClickHouse 或 Doris 對應 Lab；建立事件表（timestamp、service、env、level、message），使用小批次測試資料。

### 操作指令／查詢範例

```bash
SELECT service, count(*) FROM events WHERE level = 'ERROR' GROUP BY service;
```

## 4. 怎麼知道成功？

比對來源筆數與匯入結果，驗證資料時間、重複、漏失、查詢延遲。

## 5. Kubernetes／容器部署方法

依兩種資料庫的 Operator 與儲存配置部署，再使用 collector/queue 匯入；保留重試、DLQ、schema 版本。

## 6. 維護、調校與排障

按時間與常用過濾條件規劃 partition/sort/distribution；控制小批次、TTL、compaction 與高成本查詢。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://doris.apache.org/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
