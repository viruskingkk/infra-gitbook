# 訊息佇列、串流與分散式傳遞｜名詞解說

每項保留英文常用名稱，提供中文白話解釋與實務例子。縮寫可能在不同產品有不同意思，請按文章語境閱讀。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 實際例子或注意事項 |
| --- | --- | --- | --- |
| MQ | Message Queue | 訊息佇列；透過訊息解耦發送與處理。 | 訂單通知交給背景 worker。 |
| Producer | Producer | 生產者；發送訊息的應用。 | 訂單系統發布事件。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| Queue | Queue | 佇列；待處理訊息的集合，具體語意依產品。 | 工作派送。 |
| Topic | Topic | 主題；依名稱組織訊息或事件。 | orders topic。 |
| Partition | Partition | 分區；將資料或事件拆成可獨立處理的單位。 | Kafka partition 內有順序。 |
| Consumer Group | Consumer group | 消費群組；協調一組消費者分擔訊息。 | Kafka group 內分配 partitions。 |
| Offset | Offset | 訊息位置或消費進度。 | Kafka offset 不等同業務已正確完成。 |
| Lag | Consumer / replication lag | 落後量；已產生資料與處理或複寫進度的差距。 | 可用訊息數、位元組或時間衡量，依產品。 |
| Backlog | Backlog | 積壓；尚待處理的工作或訊息。 | 輸入長期大於處理量時增加。 |
| ACK | Acknowledgement | 確認訊息；表示某階段已收到或處理，依協定。 | Broker ACK 不代表交易成功。 |
| Publisher Confirm | Publisher confirm | RabbitMQ 對發送者的 broker 確認機制。 | 與 consumer ACK 分開。 |
| DLQ | Dead Letter Queue | 死信佇列；保存符合失敗或路由條件的訊息。 | 供受控調查及重放。 |
| Retry | Retry | 重試；失敗後再次執行。 | 需要上限、退避及冪等。 |
| Prefetch | Prefetch | 預取；限制或控制消費者提前取得的訊息量。 | RabbitMQ 以 unacked 量為重要考量。 |
| AMQP | Advanced Message Queuing Protocol | 訊息佇列通訊協定家族，版本間不一定相容。 | RabbitMQ 常用 AMQP 0-9-1。 |
| JMS | Java Message Service | Java 訊息 API 規格，現稱 Jakarta Messaging 的相關演進。 | ActiveMQ 的常見客戶端介面。 |
| Exchange | Exchange | RabbitMQ 路由元件；依類型及 binding 將訊息送至 queue。 | direct、topic、fanout。 |
| Binding | Binding | RabbitMQ exchange 與 queue 等目的地的路由關聯。 | 以 routing key 配對。 |
| KRaft | Kafka Raft metadata mode | Kafka 使用 Raft 類共識機制管理叢集 metadata 的模式。 | 不需 ZooKeeper 的現代部署。 |
| ISR | In-Sync Replicas | Kafka 同步副本集合；符合追趕條件的副本。 | ISR 下降需檢查 broker、網路及磁碟。 |
| RF | Replication Factor | 副本因子；每個分區配置的副本數。 | RF=3 需要足夠 broker。 |
| BookKeeper | Apache BookKeeper | 分散式持久化日誌儲存系統。 | Pulsar 使用 bookie 儲存 ledger。 |
| Ledger | Ledger | BookKeeper 的追加式紀錄序列。 | Pulsar 持久訊息的底層儲存單位。 |
| Subscription | Subscription | 訂閱；定義消費進度及分配語意，依 MQ 產品。 | Pulsar subscription。 |
| NameServer | RocketMQ NameServer | RocketMQ 的路由資訊服務。 | 提供 broker/topic 路由。 |
| JetStream | NATS JetStream | NATS 的持久訊息、重播及消費確認能力。 | 不同於 Core NATS 的基本 pub/sub。 |
| Pub/Sub | Publish/Subscribe | 發布／訂閱；發送者發布至主題，訂閱者接收。 | NATS subject。 |
| Outbox | Transactional Outbox | 交易寄件匣模式；業務資料及待發事件一起提交，再轉送。 | relay 仍可能重複發布。 |
| At-least-once | At-least-once delivery | 至少一次傳遞；可能重複，需消費端冪等。 | 避免重複執行交易。 |
| Exactly-once | Exactly-once semantics | 恰好一次語意；必須明確界定所保證的系統範圍。 | broker 保證不必然涵蓋外部 DB。 |
| Backpressure | Backpressure | 背壓；下游能力不足時限制上游或調節流量。 | 避免無限制積壓。 |

[回到技術名詞索引](README.md)
