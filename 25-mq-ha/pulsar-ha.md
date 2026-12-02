# Pulsar Production：Broker、BookKeeper、Metadata 與 Backlog

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| Backlog | Backlog | 積壓；尚待處理的工作或訊息。 | 輸入長期大於處理量時增加。 |
| BookKeeper | Apache BookKeeper | 分散式持久化日誌儲存系統。 | Pulsar 使用 bookie 儲存 ledger。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |
| Ledger | Ledger | BookKeeper 的追加式紀錄序列。 | Pulsar 持久訊息的底層儲存單位。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| Topic | Topic | 主題；依名稱組織訊息或事件。 | orders topic。 |
| DLQ | Dead Letter Queue | 死信佇列；保存符合失敗或路由條件的訊息。 | 供受控調查及重放。 |
| Subscription | Subscription | 訂閱；定義消費進度及分配語意，依 MQ 產品。 | Pulsar subscription。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Pulsar 的 broker 與持久化 ledger 分離，容量及故障分別評估。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

BookKeeper ensemble、write quorum、ack quorum 決定持久化策略；broker 副本數不能代替 BookKeeper 冗餘。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["Broker"]
  N2["BookKeeper ensemble / quorum"]
  N3["Subscription"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先完成官方 standalone Lab；進階依官方 Helm/叢集版本建立 metadata、broker、bookie 及 PVC，核對 quorum 及 failure domain。

### 操作範例

```bash
pulsar-admin brokers healthcheck
pulsar-admin topics stats persistent://public/default/demo
# 使用實際獲准 admin endpoint 及 auth
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

Backlog 高查 subscription、consumer、ack、bookie disk/ledger latency 與 broker throttling；retention/TTL 不可未核准縮短來丟棄訊息。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

使用測試 topic 驗證 bookie/broker 故障、訊息收發、backlog recovery 與 DLQ；核對儲存容量。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://pulsar.apache.org/docs/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
