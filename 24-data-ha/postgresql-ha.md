# PostgreSQL HA：Streaming Replication、WAL、PITR 與故障切換

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| WAL | Write-Ahead Log | 預寫式日誌；先記錄變更再更新資料頁等結構。 | PostgreSQL 恢復及 streaming replication；SQLite 也有自己的 WAL。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| PITR | Point-in-Time Recovery | 時間點還原；利用備份及變更日誌回復至指定時間。 | 需要完整且相容的備份與日誌。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Primary | Primary | 主節點；依拓撲通常承擔主要寫入。 | 需防止雙 writer。 |
| Standby | Standby | 備援節點；可準備接替主節點。 | 提升前需確認資料及 fencing。 |
| Replication Slot | Replication slot | PostgreSQL 保留複寫所需 WAL 等資訊的機制。 | 落後 slot 可能造成磁碟膨脹。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| RTO | Recovery Time Objective | 復原時間目標；服務允許中斷多久。 | 例如希望 15 分鐘內恢復，並非實測結果。 |
| RPO | Recovery Point Objective | 復原點目標；可接受回復點與故障時間的差距。 | 5 分鐘 RPO 代表可接受至多約 5 分鐘的資料遺失窗口。 |
| I/O | Input / Output | 輸入輸出；例如磁碟讀寫及網路傳輸。 | 磁碟延遲可能拖慢 DB。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| Fencing | Fencing | 隔離故障或舊主節點，防止其繼續寫入。 | DB 選主時避免雙主寫入。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** PostgreSQL 實體複寫以 WAL 傳遞變更，邏輯複寫依 publication/subscription 同步特定資料。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

同步複寫降低部分故障的資料遺失風險，但增加延遲及可能的可用性取捨。Replication slot 避免 WAL 過早移除，落後的 slot 可能塞滿磁碟。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Writer"]
  N1["Primary"]
  N2["WAL archive / Standby"]
  N3["Failover controller"]
  N4["Clients"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先使用既有 [PostgreSQL 單機 Lab](../19-labs/postgresql.md)，建立測試表，執行 pg_dump，再以隔離資料庫 pg_restore。HA Lab 需另外依版本建立 replication user、TLS/pg_hba、base backup、standby 與可控 failover；不把雙 Deployment 當複寫。

### 操作範例

```sql
-- 在已授權 primary psql session 執行
SELECT application_name,state,sync_state,
       pg_wal_lsn_diff(pg_current_wal_lsn(),replay_lsn) AS replay_bytes_behind
FROM pg_stat_replication;
SELECT slot_name,active,restart_lsn FROM pg_replication_slots;
-- 在 standby 執行
SELECT pg_is_in_recovery(),pg_last_wal_replay_lsn();
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

若 lag 增加，分別檢查網路、WAL send/receive、replay I/O、長交易與 slot。Promotion 前確保舊 primary fencing、寫入路由與資料一致性。PITR 需要 base backup 與完整 WAL archive。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

在隔離拓撲寫入測試交易、記錄已提交 ID、演練故障切換，對比遺失交易及 RTO/RPO；不要用正式資料測試。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.postgresql.org/docs/current/warm-standby.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
