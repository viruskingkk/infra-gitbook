# MySQL HA：GTID、Binlog、Replica 與 PITR

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| GTID | Global Transaction Identifier | MySQL 全域交易識別碼。 | 辨識已執行交易，仍需一致性驗證。 |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| Binlog | Binary log | MySQL 二進位變更日誌。 | 複寫與 PITR。 |
| PITR | Point-in-Time Recovery | 時間點還原；利用備份及變更日誌回復至指定時間。 | 需要完整且相容的備份與日誌。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| InnoDB | InnoDB | MySQL 常用交易型儲存引擎。 | 支援交易、索引及 MVCC。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** MySQL 複寫可以非同步、半同步或 Group Replication 等方式運行，依 workload 設計。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

GTID 幫助辨識已執行交易，但不能代替資料一致性檢查。非同步 replica 可能落後；Seconds_Behind_Source 有限制。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Primary"]
  N1["Binlog / GTID"]
  N2["Replica"]
  N3["Router / Failover"]
  N4["Application"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先完成 [MySQL Lab](../19-labs/mysql.md)。練習以 mysqldump --single-transaction 備份純 InnoDB 測試表，還原至獨立 DB。HA 需依版本設定 server_id、binlog/GTID、TLS、replication user 和初始化快照。

### 操作範例

```sql
-- MySQL 8.x，獲准 replica session
SHOW REPLICA STATUS\G
SHOW GLOBAL STATUS LIKE 'Threads_connected';
SELECT @@GLOBAL.gtid_executed;
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

檢查 IO/SQL thread、last error、GTID、relay log、disk 與長交易。避免盲目跳過 replication error 或 reset replica；failover 必須先隔離舊 writer。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

比較複寫前後測試交易及校驗結果，演練讀寫路由、故障與重新加入。PITR 需備份及 binlog 保留，還原驗證優先。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://dev.mysql.com/doc/refman/8.4/en/replication.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 互動動畫與故障演練

### MySQL 主從複寫與切換

![MySQL 主從複寫與切換](../.gitbook/assets/lab-mysql.svg)

[開啟互動播放器：MySQL 主從複寫與切換](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#mysql) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** Primary 故障：先隔離舊主，檢查候選副本 GTID 與 lag，核准升主並切換連線；可能遺失未複寫資料。
