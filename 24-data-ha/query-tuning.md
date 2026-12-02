# 資料庫效能排查：EXPLAIN、Lock、Index、I/O 與連線池

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Index | Database index | 索引；加快特定查詢的資料結構。 | 同時增加寫入與儲存成本。 |
| EXPLAIN | EXPLAIN | 顯示查詢執行計畫的 SQL 指令。 | EXPLAIN ANALYZE 可能真的執行查詢。 |
| I/O | Input / Output | 輸入輸出；例如磁碟讀寫及網路傳輸。 | 磁碟延遲可能拖慢 DB。 |
| Lock | Lock | 鎖；協調對共享資料的並行存取。 | 長交易可能阻塞其他查詢。 |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| CPU | Central Processing Unit | 中央處理器；執行程式指令。 | 高 CPU 需找出實際程序。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 調校前先找出真實瓶頸，避免照抄一組萬用參數。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

慢查詢可能來自無索引掃描、估算錯誤、鎖、連線排隊、磁碟或上游 timeout。加 index 有寫入與 storage 成本。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Slow request"]
  N1["Query plan"]
  N2["Lock / CPU / I/O"]
  N3["Controlled change"]
  N4["Compare"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在 Lab 建立 orders(id,status,created_at) 表與測試資料，依常見 WHERE/ORDER BY 設計候選索引；比較查詢計畫及相同資料量。

### 操作範例

```sql
-- 以下需先建立 Lab orders 表
EXPLAIN SELECT id FROM orders WHERE status = 'PAID' ORDER BY created_at DESC;
-- PostgreSQL: SELECT * FROM pg_stat_activity;
-- MySQL: SHOW PROCESSLIST;
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

EXPLAIN ANALYZE 可能實際執行 SQL，不能對正式高風險查詢無條件使用。調整索引、統計、pool 及 buffer 時只改一項並監控。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

比較 P95、掃描行數、CPU/I/O、鎖、寫入成本及 query plan；保留變更版本及回滾條件。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.postgresql.org/docs/current/using-explain.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
