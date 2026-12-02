# ClickHouse：列式 OLAP、MergeTree 與日誌分析

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| MergeTree | MergeTree | ClickHouse 儲存引擎家族；以資料 part 合併等機制支援分析。 | ORDER BY 決定排序鍵。 |
| OLAP | Online Analytical Processing | 線上分析處理；偏大量資料掃描與聚合。 | 報表及日誌分析。 |
| OLTP | Online Transaction Processing | 線上交易處理；偏大量短交易及一致性。 | 訂單、付款。 |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| Keeper | ClickHouse Keeper | ClickHouse 的分散式協調服務。 | 協調複寫及中繼資訊，不是全部表資料。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 高速聚合、欄式資料及資料保留。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

ClickHouse 以欄式儲存及批次寫入支援大量分析。排序鍵與分區決定掃描效率；不要用 OLTP 逐行 UPDATE 思維。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Ingest"]
  N1["MergeTree"]
  N2["Part / Merge"]
  N3["SQL aggregation"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 Compose Lab。建立 MergeTree 測試表，再插入少量事件。

**完整可複製練習配置：** [開啟 Lab](../19-labs/clickhouse.md)。

### 操作指令／查詢範例

```bash
docker compose exec db clickhouse-client --user lab --password
# 登入後執行：
# CREATE TABLE lab.events (ts DateTime, service String, code UInt16) ENGINE=MergeTree ORDER BY (service,ts);
# INSERT INTO lab.events VALUES (now(),'web',200);
# SELECT service,count() FROM lab.events GROUP BY service;
```

## 4. 怎麼知道成功？

查詢成功後檢查 system.parts、system.query_log（依配置）；備份並在隔離環境復原。

## 5. Kubernetes／容器部署方法

採維護中的 ClickHouse Operator 或官方支援部署方式；ReplicatedMergeTree 需 Keeper 及正確 replica 配置，不能僅增加副本。

## 6. 維護、調校與排障

減少小批次寫入，觀察 merge backlog、parts、memory、disk 與 query latency；分區避免過度細碎，TTL 控制保留。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://clickhouse.com/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
