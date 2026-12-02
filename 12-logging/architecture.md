# Logging 架構、欄位、保留與選型

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Logs | Logs | 日誌；記錄事件及上下文。 | 查某筆請求的錯誤。 |
| Cardinality | Cardinality | 基數；不同 label 組合或值的數量。 | 使用 user ID 當 label 可能造成資源爆量。 |
| Label | Label | 標籤；用於識別、篩選或分組，語意依系統。 | service/env 適合作監控標籤。 |
| ELK | Elasticsearch, Logstash, Kibana | 常見集中式日誌與搜尋分析組合。 | 收集、解析、索引及查詢。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 收集、清洗、索引、查詢與稽核。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

ELK/OpenSearch 適合搜尋；Loki 以 label 導引日誌；ClickHouse/Doris 支援 SQL 分析；雲端 Logs 為託管服務。Graylog 提供日誌管理工作流。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Apps"]
  N1["Collector"]
  N2["Buffer / Pipeline"]
  N3["Storage"]
  N4["Query"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

先定義 JSON 欄位（timestamp、level、service、env、trace_id、message），去識別化敏感欄位；在 Lab 送一筆 synthetic record。

### 操作指令／查詢範例

```bash
docker logs --since 10m demo-web
kubectl -n handbook-lab logs deployment/demo-web --tail=50
```

## 4. 怎麼知道成功？

由來源查到同一筆測試紀錄，核對 timestamp、tenant、延遲與丟失。

## 5. Kubernetes／容器部署方法

使用 Fluent Bit、Fluentd、Vector、Alloy 或 OpenTelemetry Collector 作為 DaemonSet/collector；需配置適當 RBAC、buffer、資源與 TLS。

## 6. 維護、調校與排障

監控 ingest rate、retry/drop、queue、query latency、retention、hot/cold 容量；避免高 cardinality 與不必要個資收集。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.fluentbit.io/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
