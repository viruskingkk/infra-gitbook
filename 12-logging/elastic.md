# ELK / Elastic Stack：Elasticsearch、Logstash、Kibana

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| ELK | Elasticsearch, Logstash, Kibana | 常見集中式日誌與搜尋分析組合。 | 收集、解析、索引及查詢。 |
| Shard | Shard | 搜尋索引或資料分片，依產品定義。 | Elasticsearch primary shard 與 replica shard 不同。 |
| ILM | Index Lifecycle Management | Elastic 索引生命週期管理。 | 管理 rollover、分層及保留。 |
| GC | Garbage Collection | 垃圾回收；釋放不再使用的受管理記憶體。 | GC pause 可能造成延遲。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 全文搜尋、管道及視覺化。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Elasticsearch 提供索引與查詢，Logstash 解析及轉送，Kibana 顯示。ELK 安裝需選相容的相同版本系列並保留安全控制。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Fluent Bit / Beats"]
  N1["Logstash"]
  N2["Elasticsearch"]
  N3["Kibana"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依 Elastic 官方 Docker Compose quickstart 建立 Elasticsearch/Kibana，保留預設認證及 TLS；再添加同版本 Logstash，使用獲准的 ingest identity。

### 操作指令／查詢範例

```bash
docker compose ps
docker compose logs --tail 50
# 在 Kibana Dev Tools 使用 GET _cluster/health 與 GET _cat/indices?v
```

## 4. 怎麼知道成功？

用測試資料驗證 index、mapping、timestamp 與查詢；yellow 單節點可能來自 replica 無法配置，須查證。

## 5. Kubernetes／容器部署方法

採 Elastic Cloud on Kubernetes (ECK) operator，使用 CR、PVC、TLS 及 Service；Logstash 依支援方式部署。

## 6. 維護、調校與排障

觀察 heap、GC、shard size、indexing rate、disk watermark、mapping explosion；使用 ILM、data stream、合理 shard 及保留。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.elastic.co/guide/en/elasticsearch/reference/current/docker.html)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
