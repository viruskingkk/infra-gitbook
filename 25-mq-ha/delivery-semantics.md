# 訊息可靠性：At-least-once、冪等、Outbox 與 DLQ

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| At-most-once | At-most-once delivery | 至多一次傳遞；可能未收到，不會按該保證重複傳遞。 | 可接受遺失的特定場景。 |
| Idempotency | Idempotency | 冪等性；重複處理相同請求或事件不造成額外不當效果。 | 依事件 ID 防止重複扣款。 |
| DLQ | Dead Letter Queue | 死信佇列；保存符合失敗或路由條件的訊息。 | 供受控調查及重放。 |
| Outbox | Transactional Outbox | 交易寄件匣模式；業務資料及待發事件一起提交，再轉送。 | relay 仍可能重複發布。 |
| At-least-once | At-least-once delivery | 至少一次傳遞；可能重複，需消費端冪等。 | 避免重複執行交易。 |
| ACK | Acknowledgement | 確認訊息；表示某階段已收到或處理，依協定。 | Broker ACK 不代表交易成功。 |
| Retry | Retry | 重試；失敗後再次執行。 | 需要上限、退避及冪等。 |
| Exactly-once | Exactly-once semantics | 恰好一次語意；必須明確界定所保證的系統範圍。 | broker 保證不必然涵蓋外部 DB。 |
| Commit | Commit | 版本控制中的變更快照紀錄。 | 可追蹤某次配置更新。 |
| API | Application Programming Interface | 應用程式介面；定義系統間的呼叫方式。 | CLI 或自動化呼叫雲端 API。 |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 端到端業務成功不是 broker 的一個 ACK 可以保證。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

At-most-once 可能丟失；at-least-once 可能重複；exactly-once 的範圍需明確界定，不必然涵蓋外部 DB/API。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Business transaction + Outbox"]
  N1["Publish"]
  N2["Consumer"]
  N3["Dedup / DB"]
  N4["ACK"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在 Lab 使用合成 message ID，模擬同一訊息收到兩次；以資料庫 unique constraint 或 inbox table 做受控去重。

### 操作範例

```bash
# 示意：同一事件只在同一交易內記錄一次
# BEGIN
# INSERT INTO inbox(event_id) VALUES (...) ON CONFLICT DO NOTHING
# 若成功新增，才執行相應業務更新
# COMMIT 後 ACK
# 語法為 PostgreSQL 概念，需依資料庫調整
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

Retry 指數退避、有上限與 jitter；不可無限 retry。DLQ 需人工/受控重放及責任人；Outbox relay 可能重複發布。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

模擬 commit 後 ACK 前 crash、重複回呼、下游 timeout、DLQ replay；核對業務資料沒有重複更新。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://kafka.apache.org/documentation/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
