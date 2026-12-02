# Apache Kafka：Topic、Partition、Consumer Group 與 KRaft

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| Partition | Partition | 分區；將資料或事件拆成可獨立處理的單位。 | Kafka partition 內有順序。 |
| Consumer Group | Consumer group | 消費群組；協調一組消費者分擔訊息。 | Kafka group 內分配 partitions。 |
| Topic | Topic | 主題；依名稱組織訊息或事件。 | orders topic。 |
| KRaft | Kafka Raft metadata mode | Kafka 使用 Raft 類共識機制管理叢集 metadata 的模式。 | 不需 ZooKeeper 的現代部署。 |
| Offset | Offset | 訊息位置或消費進度。 | Kafka offset 不等同業務已正確完成。 |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| Lag | Consumer / replication lag | 落後量；已產生資料與處理或複寫進度的差距。 | 可用訊息數、位元組或時間衡量，依產品。 |
| ISR | In-Sync Replicas | Kafka 同步副本集合；符合追趕條件的副本。 | ISR 下降需檢查 broker、網路及磁碟。 |
| RF | Replication Factor | 副本因子；每個分區配置的副本數。 | RF=3 需要足夠 broker。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Producer | Producer | 生產者；發送訊息的應用。 | 訂單系統發布事件。 |
| Queue | Queue | 佇列；待處理訊息的集合，具體語意依產品。 | 工作派送。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 分散式事件串流與重播。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Partition 內提供順序；consumer group 分配 partition。KRaft 管理 metadata，現代 Kafka 不一定需要 ZooKeeper，依版本確認。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Producer"]
  N1["Topic / Partition"]
  N2["Broker"]
  N3["Consumer group"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方 Kafka Quickstart 使用相符的 apache/kafka image；下方命令示範官方 4.x single-node Lab（非 HA）。

### 操作指令／查詢範例

```bash
docker run -d --name kafka-lab -p 127.0.0.1:9092:9092 apache/kafka:4.0.0
docker exec kafka-lab /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic demo --partitions 1 --replication-factor 1
docker exec kafka-lab /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --describe --topic demo
```

## 4. 怎麼知道成功？

依 quickstart 使用 console producer/consumer，確認寫入、讀取與 consumer offset。

## 5. Kubernetes／容器部署方法

使用 Strimzi 等維護中的 Kafka Operator，設定 KRaft controller/broker、listener、replication factor、min.insync.replicas 與 persistent storage。

## 6. 維護、調校與排障

監控 consumer lag、under-replicated partitions、ISR、disk、request latency；依吞吐及 key 分布決定 partition，控制 retention。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kafka.apache.org/40/getting-started/quickstart/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 實戰：完整訊息收發、Consumer Group、Offset 與 Lag

Kafka 不是傳統「讀取即刪除」的 queue。訊息按 retention 保留；consumer group 用 offset 追蹤進度，不同 group 可以各自重播。partition 內有順序，跨 partition 不保證全域順序。

```mermaid
flowchart LR
 P["Producer key"] --> A["Partition 0"]
 P --> B["Partition 1"]
 A --> C["Consumer A / group 1"]
 B --> D["Consumer B / group 1"]
 A --> E["Independent group 2"]
 B --> E
```

### 單節點 Lab 收發

先依前文啟動具名 kafka-lab 容器、確認 image 與 broker ready。以下使用官方 image 內 CLI，建立獨立 topic，RF=1 僅適合 Lab。

```bash
docker exec kafka-lab /opt/kafka/bin/kafka-topics.sh \
 --bootstrap-server localhost:9092 --create --topic handbook-orders \
 --partitions 2 --replication-factor 1
printf 'order-1:PAID\norder-2:NEW\n' | docker exec -i kafka-lab \
 /opt/kafka/bin/kafka-console-producer.sh --bootstrap-server localhost:9092 \
 --topic handbook-orders --property parse.key=true --property key.separator=:
docker exec kafka-lab /opt/kafka/bin/kafka-console-consumer.sh \
 --bootstrap-server localhost:9092 --topic handbook-orders \
 --group handbook-demo --from-beginning --max-messages 2 --timeout-ms 15000
docker exec kafka-lab /opt/kafka/bin/kafka-consumer-groups.sh \
 --bootstrap-server localhost:9092 --describe --group handbook-demo
```

預期讀到兩筆（順序可能依 partition 而不同）；console consumer offset 提交具時間差，group 命令需等狀態穩定。若先前 group 已消費，不一定重讀；使用全新測試 group，不修改正式 group offset。

### Production 配置與維運

| 設定 | 觀念 |
|---|---|
| partitions | 影響並行與 key 分布；過多增加 metadata/資源 |
| replication.factor | 每 partition 副本數；受 broker 數限制 |
| min.insync.replicas + acks=all | 一致性及可用性取捨 |
| retention.ms / bytes | 保存期限／空間；不是無限儲存 |
| max.poll.interval.ms | consumer 長時間處理可能 rebalance |

假設 1,000 msg/s、平均 1 KiB，單日約 88.5 GB 原始資料（十進位），RF=3、保留 7 天約 1.86 TB，尚未考慮壓縮、索引、headroom 與實際流量。不能單以磁碟容量取代 broker 網路/IO 壓測。

Lag 增加時先查 produce rate、consume rate、partition skew、consumer error、DB latency 及 rebalance；ISR 縮小另查 broker/disk/network。避免直接 reset offset 或刪 topic。備份與跨叢集複寫、ACL/TLS、Schema 相容及冪等需另行設計。

延伸：[Kafka HA](../25-mq-ha/kafka-ha.md)、[訊息可靠性](../25-mq-ha/delivery-semantics.md)。本次未實機運行 Kafka；以上為預期行為。
