# Kafka Production：KRaft、ISR、Consumer Lag 與容量

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| ISR | In-Sync Replicas | Kafka 同步副本集合；符合追趕條件的副本。 | ISR 下降需檢查 broker、網路及磁碟。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| Lag | Consumer / replication lag | 落後量；已產生資料與處理或複寫進度的差距。 | 可用訊息數、位元組或時間衡量，依產品。 |
| KRaft | Kafka Raft metadata mode | Kafka 使用 Raft 類共識機制管理叢集 metadata 的模式。 | 不需 ZooKeeper 的現代部署。 |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| Topic | Topic | 主題；依名稱組織訊息或事件。 | orders topic。 |
| Partition | Partition | 分區；將資料或事件拆成可獨立處理的單位。 | Kafka partition 內有順序。 |
| Offset | Offset | 訊息位置或消費進度。 | Kafka offset 不等同業務已正確完成。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |
| Producer | Producer | 生產者；發送訊息的應用。 | 訂單系統發布事件。 |
| Consumer Group | Consumer group | 消費群組；協調一組消費者分擔訊息。 | Kafka group 內分配 partitions。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Kafka 透過 partition replica、leader、ISR 與 controller quorum 管理可靠性。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

replication.factor、min.insync.replicas、acks=all 需一起理解。ISR 不足時可能拒絕寫入；這是可用性與資料保護的取捨。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Producer"]
  N1["Partition leader"]
  N2["ISR replicas"]
  N3["Consumer group"]
  N4["Offset"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

使用既有 Kafka Lab，建立 topic 及測試 consumer group。真正 HA Lab 另部署符合版本的多 broker、KRaft controller quorum 與獨立儲存。

### 操作範例

```bash
kafka-topics.sh --bootstrap-server localhost:9092 --describe --topic demo
kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group demo-group
# 若需認證，使用獲准 --command-config 設定檔
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

lag 增加先查 producer rate、consumer throughput、rebalance、partition skew 與下游 DB；ISR/URP 查 broker、網路、disk。不要為清除 lag 直接 reset offset 或刪 topic。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

在測試叢集故障演練前後核對已確認訊息、offset、ISR、consumer 重連及資料重複。監控 retention、disk 與 controller。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://kafka.apache.org/43/operations/basic-kafka-operations/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
