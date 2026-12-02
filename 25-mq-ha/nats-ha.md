# NATS JetStream：Cluster、Replica、Consumer 與儲存

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| JetStream | NATS JetStream | NATS 的持久訊息、重播及消費確認能力。 | 不同於 Core NATS 的基本 pub/sub。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Core NATS 與 JetStream 的持久化、確認與重播語意不同。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

JetStream stream replica 數及底層儲存影響耐久性。Consumer ack、ack wait 與 max deliver 影響重送。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Publish"]
  N1["NATS cluster"]
  N2["JetStream stream replicas"]
  N3["Durable consumer"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先建立獨立 NATS Lab；進階依官方 cluster/JetStream 指引配置三節點、routes、account、TLS、各自 volume；使用測試 subject。

### 操作範例

```bash
nats server check connection
nats stream info DEMO
nats consumer info DEMO WORKER
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

CLI 需已配置測試 context。查 stream leader/replicas、disk、consumer pending/ack pending 及 slow consumer；避免未核准 purge stream。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

驗證 durable consumer 重連、ack timeout、重送及故障後資料；依業務設計冪等。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.nats.io/nats-concepts/jetstream)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
