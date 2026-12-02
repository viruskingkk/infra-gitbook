# 監控、日誌、告警與可觀測性｜名詞解說

每項保留英文常用名稱，提供中文白話解釋與實務例子。縮寫可能在不同產品有不同意思，請按文章語境閱讀。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 實際例子或注意事項 |
| --- | --- | --- | --- |
| Observability | Observability | 可觀測性；由系統輸出推斷內部狀態的能力。 | 結合 metrics、logs、traces。 |
| Metrics | Metrics | 指標；可量化的時間序列或數值。 | CPU、RPS、錯誤率。 |
| Logs | Logs | 日誌；記錄事件及上下文。 | 查某筆請求的錯誤。 |
| Traces | Distributed traces | 分散式追蹤；記錄請求跨服務的執行路徑。 | 定位 API→DB 耗時。 |
| Trace ID | Trace identifier | 追蹤識別碼；關聯同一請求的 spans 或日誌。 | 不適合直接當高基數 Loki label。 |
| Exporter | Exporter | 將系統指標轉為監控可讀格式的元件。 | node exporter。 |
| Scrape | Scrape | Prometheus 定期向端點拉取指標。 | target UP 代表抓取成功，不代表業務健康。 |
| TSDB | Time Series Database | 時序資料庫；保存帶時間戳的指標。 | Prometheus 本機儲存。 |
| PromQL | Prometheus Query Language | Prometheus 指標查詢語言。 | rate(counter[5m])。 |
| LogQL | Loki Query Language | Grafana Loki 日誌查詢語言。 | 依 label 選 stream 再過濾內容。 |
| KQL | Kusto Query Language | Azure Monitor Logs 使用的 Kusto 查詢語言；其他產品也可能有同名縮寫。 | ContainerLogV2 查詢。 |
| Counter | Counter | 單調增加的指標，程序重啟等情形可重設。 | HTTP request count。 |
| Gauge | Gauge | 可升可降的指標。 | 記憶體使用量、queue depth。 |
| Histogram | Histogram | 以分桶等方式記錄觀測值分布。 | 估算 request latency 分位數。 |
| P95 | 95th percentile | 第 95 百分位數；約 95% 觀測值不高於此值。 | P95 latency 200ms 不代表所有請求 200ms。 |
| P99 | 99th percentile | 第 99 百分位數；觀察尾端延遲。 | 長尾可能影響少數交易。 |
| Cardinality | Cardinality | 基數；不同 label 組合或值的數量。 | 使用 user ID 當 label 可能造成資源爆量。 |
| Label | Label | 標籤；用於識別、篩選或分組，語意依系統。 | service/env 適合作監控標籤。 |
| Dashboard | Dashboard | 儀表板；整合視覺化指標與查詢。 | 顯示服務健康與趨勢。 |
| Datasource | Data source | 資料來源；提供 Grafana 等工具查詢的後端。 | Prometheus 或 Loki。 |
| Alert | Alert | 告警；符合指定條件的事件。 | 附 severity、owner、runbook。 |
| Silence | Silence | 暫時抑制符合條件的告警通知。 | 有到期時間，不等同修復。 |
| Inhibition | Inhibition | 依其他告警狀態抑制相關通知。 | 上游斷線時抑制重複下游通知。 |
| ELK | Elasticsearch, Logstash, Kibana | 常見集中式日誌與搜尋分析組合。 | 收集、解析、索引及查詢。 |
| Index Set | Index Set | Graylog 管理一組索引及其生命週期的配置。 | 依資料與保留需求分組。 |
| Shard | Shard | 搜尋索引或資料分片，依產品定義。 | Elasticsearch primary shard 與 replica shard 不同。 |
| ILM | Index Lifecycle Management | Elastic 索引生命週期管理。 | 管理 rollover、分層及保留。 |
| ISM | Index State Management | OpenSearch 索引狀態管理。 | 按政策轉換索引狀態。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |
| Ingestion | Ingestion | 資料攝取；收集及寫入後端的流程。 | 監控寫入速率與失敗。 |
| GELF | Graylog Extended Log Format | Graylog 延伸日誌格式。 | 結構化傳送日誌。 |
| SNMP | Simple Network Management Protocol | 簡易網路管理協定；查詢設備狀態等。 | 交換器介面與流量監控，優先受控 SNMPv3。 |
| IPMI | Intelligent Platform Management Interface | 智慧平台管理介面；常用於硬體帶外監控與管理。 | 管理網路需隔離。 |
| DCR | Data Collection Rule | Azure Monitor 資料收集規則。 | 定義來源與收集目的地。 |
| JVM | Java Virtual Machine | Java 虛擬機；執行 Java 程式。 | Elasticsearch/OpenSearch 需觀察 heap 與 GC。 |
| GC | Garbage Collection | 垃圾回收；釋放不再使用的受管理記憶體。 | GC pause 可能造成延遲。 |

[回到技術名詞索引](README.md)
