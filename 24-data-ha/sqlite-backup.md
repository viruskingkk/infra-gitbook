# SQLite 進階：WAL、Lock、Checkpoint 與一致性備份

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| WAL | Write-Ahead Log | 預寫式日誌；先記錄變更再更新資料頁等結構。 | PostgreSQL 恢復及 streaming replication；SQLite 也有自己的 WAL。 |
| Checkpoint | Checkpoint | 檢查點；記錄可恢復或處理進度，依產品而異。 | SQLite WAL checkpoint 與 TiCDC checkpoint 不同。 |
| Lock | Lock | 鎖；協調對共享資料的並行存取。 | 長交易可能阻塞其他查詢。 |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** SQLite 是嵌入式資料庫；WAL 允許讀寫並行程度提高，但同一時間仍只有一個 writer。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

長讀交易可能阻礙 checkpoint，WAL 檔可能成長；備份主 DB 檔而漏掉 WAL 可能不一致。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Application"]
  N1["SQLite DB"]
  N2["WAL"]
  N3["Checkpoint"]
  N4["Online backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在空白 Lab 路徑建立 demo.db，插入測試資料後用 sqlite3 .backup 產生獨立備份。

### 操作範例

```bash
sqlite3 demo.db 'PRAGMA journal_mode=WAL; CREATE TABLE IF NOT EXISTS items(id INTEGER PRIMARY KEY); INSERT INTO items DEFAULT VALUES;'
sqlite3 demo.db '.backup demo-backup.db'
sqlite3 demo-backup.db 'PRAGMA integrity_check; SELECT count(*) FROM items;'
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

監控寫入競爭、busy_timeout、長交易、檔案大小；備份前後不直接刪除 -wal/-shm。網路檔案系統鎖定與 WAL 限制需確認。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

備份 integrity_check 回傳 ok，筆數相符；在獨立檔案上模擬復原。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://sqlite.org/wal.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
