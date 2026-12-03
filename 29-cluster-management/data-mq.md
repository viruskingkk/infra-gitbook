# DB、NoSQL 與 MQ 集群統一維運：複寫、分片、選主與資料保護

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 名詞解說
| 名詞 | 中文 | 重要差異 |
|---|---|---|
| Replication | 複寫 | 同一資料的副本，不能代替備份 |
| Sharding | 分片 | 將不同資料分布在不同節點 |
| Leader/Primary | 領導者／主節點 | 依協定或產品管理寫入 |
| Lag | 延遲／落後量 | 複寫或消費進度差距，單位不一定相同 |
| ISR | In-Sync Replicas | Kafka 同步副本集合 |
| ACK | Acknowledgement，確認 | Broker、consumer、業務提交含義不同 |
| PITR | Point-in-Time Recovery | 還原到指定時間點的能力 |

## 2. 產品集群管理矩陣
| 技術 | 控制或協調面 | 資料面 | 核心證據 |
|---|---|---|---|
| PostgreSQL | 外部 HA controller（若有） | WAL primary/standby | writer、lag、slot、備份 |
| MySQL | replication/Group Replication（依架構） | InnoDB、binlog | GTID、IO/SQL thread |
| TiDB | PD | TiKV、TiDB、TiCDC | region、Raft、checkpoint |
| ClickHouse | Keeper（複寫表需要） | shard/replica | replica queue、parts |
| Doris | FE | BE／對應存算模式 | FE/BE health、tablet |
| Redis/Valkey | Sentinel 或 Cluster（依拓撲） | primary/replica 或 shard | role、lag、slot、memory |
| MongoDB | Replica Set election | primary/secondary | election、oplog、write concern |
| Kafka | KRaft controller（對應版本） | broker/partition | ISR、URP、consumer lag |
| RabbitMQ | cluster／quorum queue | broker/queue | ready/unacked、quorum |
| Pulsar | metadata service | broker、BookKeeper | backlog、bookie |
| RocketMQ | NameServer、適用 HA 控制器 | broker/proxy | route、store、lag |
| NATS | cluster/JetStream Raft（若啟用） | subject/stream | stream replica、ack pending |

```mermaid
flowchart LR
  A["Application writer"] --> W["Authorized writer / broker"]
  W --> R["Replication or partition replicas"]
  W --> B["Independent backup"]
  R --> V["Role / lag / consistency checks"]
  B --> T["Isolated restore"]
  V --> S["Business validation"]
  T --> S
```

## 3. 日常巡檢與指令索引
命令使用已獲准、正確版本的 client；需個別認證與實際 endpoint。命令只展示查詢，不提供跨所有產品的統一變更腳本。
```text
PostgreSQL (SQL): SELECT pg_is_in_recovery();
MySQL (SQL): SHOW REPLICA STATUS\G
Redis (redis-cli): INFO replication
MongoDB (mongosh): rs.status()
Kafka: kafka-topics.sh --bootstrap-server LAB_BROKER --describe
RabbitMQ: rabbitmqctl cluster_status
ClickHouse (SQL): SELECT database,table,queue_size,absolute_delay FROM system.replicas;
Doris (SQL): SHOW FRONTENDS; SHOW BACKENDS;
NATS: nats stream info LAB_STREAM
```

單機 Lab 可能沒有 replica/cluster 資訊。指標需以實際角色、版本與權限判讀。

## 4. 維護順序與資料風險
先查 quorum、replication lag、磁碟、備份、資料校驗、client retry、剩餘容量。一次處理一個符合產品拓撲的故障域；進行計畫性切換時停止或限制測試寫入、確認新 writer 的資料進度、隔離舊 writer、驗證應用路由。切換後依官方方式重新加入舊節點，不能直接開舊 writer。Kafka partition、Redis shard 或 RabbitMQ queue 的副本分布不能只靠總 broker 數判斷。CDC 中斷需辨識 source、sink、schema 與 checkpoint，不可任意重設 offset 丟失資料。

## 5. 深入實作
- [PostgreSQL HA](../24-data-ha/postgresql-ha.md)、[MySQL HA](../24-data-ha/mysql-ha.md)、[TiDB/TiCDC](../24-data-ha/tidb-ha.md)、[ClickHouse](../24-data-ha/clickhouse-ha.md)、[Doris](../24-data-ha/doris-ha.md)。
- [Redis/Valkey](../24-data-ha/redis-valkey-ha.md)、[MongoDB](../24-data-ha/mongodb-ha.md)。
- [Kafka](../25-mq-ha/kafka-ha.md)、[RabbitMQ](../25-mq-ha/rabbitmq-ha.md)、[Pulsar](../25-mq-ha/pulsar-ha.md)、[RocketMQ](../25-mq-ha/rocketmq-ha.md)、[NATS](../25-mq-ha/nats-ha.md)、[ActiveMQ](../25-mq-ha/activemq-ha.md)。
- [PostgreSQL 雙節點 Lab](../27-ha-labs/postgresql-replication.md)、[Redis 雙節點 Lab](../27-ha-labs/redis-replication.md)、[備份還原](../27-ha-labs/postgresql-restore.md)。

驗收要求：選一種已完成的隔離 Lab，記錄故障前後 synthetic event ID、實際 writer、讀取/寫入結果、lag、重送/重複及 RTO/RPO。本文是跨技術維運索引，不宣稱完成任何正式叢集測試。
