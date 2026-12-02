# RabbitMQ Production：Quorum Queue、Confirm、Prefetch 與 DLQ

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Queue | Queue | 佇列；待處理訊息的集合，具體語意依產品。 | 工作派送。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |
| DLQ | Dead Letter Queue | 死信佇列；保存符合失敗或路由條件的訊息。 | 供受控調查及重放。 |
| Prefetch | Prefetch | 預取；限制或控制消費者提前取得的訊息量。 | RabbitMQ 以 unacked 量為重要考量。 |
| ACK | Acknowledgement | 確認訊息；表示某階段已收到或處理，依協定。 | Broker ACK 不代表交易成功。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| Publisher Confirm | Publisher confirm | RabbitMQ 對發送者的 broker 確認機制。 | 與 consumer ACK 分開。 |
| Retry | Retry | 重試；失敗後再次執行。 | 需要上限、退避及冪等。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Quorum Queue 使用複製協定提供耐久性，與傳統 classic queue 功能有差異。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Publisher confirm 表示 broker 確認，不代表業務已處理；manual ACK 需與應用持久化及冪等設計配合。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Producer confirm"]
  N1["Exchange"]
  N2["Quorum Queue replicas"]
  N3["Consumer ACK"]
  N4["Retry / DLQ"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先完成 [RabbitMQ Lab](../19-labs/rabbitmq.md)，在管理介面建立測試 queue（quorum 類型需符合版本及 durable 條件），發送 synthetic message，檢查未 ACK 與 retry。

### 操作範例

```bash
rabbitmq-diagnostics -q ping
rabbitmqctl cluster_status
rabbitmqctl list_queues name type messages_ready messages_unacknowledged consumers
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

當 ready 高查 consumer capacity/下游；unacked 高查慢處理、prefetch、連線。disk/memory alarm 先解除資源壓力，不任意 purge queue。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

多節點 Lab 跨故障域，演練失去一成員及重連；核對確認訊息、重複與 DLQ，驗證復原後 queue health。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.rabbitmq.com/docs/quorum-queues)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
