# ClickHouse HA：Keeper、Replication、Sharding 與 Merge

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Keeper | ClickHouse Keeper | ClickHouse 的分散式協調服務。 | 協調複寫及中繼資訊，不是全部表資料。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| Sharding | Sharding | 資料分片；將不同資料分散至多個儲存單位。 | 擴展容量與吞吐，增加跨分片複雜度。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| Shard | Shard | 分片；將資料按規則分散至不同節點或分區。 | 與同資料的 replica 不同。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** ReplicatedMergeTree 提供表資料複寫；Distributed 表提供跨 shard 查詢，兩者不是同一功能。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Keeper 提供協調，並非保存所有表資料。replication queue、parts、merge 與 query memory 是常見維運指標。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["Distributed query"]
  N2["Shard"]
  N3["Replica"]
  N4["Keeper coordination"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先完成 [ClickHouse Lab](../19-labs/clickhouse.md)。多節點 Lab 依官方版本建立 Keeper quorum、remote_servers、macro 與 replicated table，不能共享同一 data volume。

### 操作範例

```sql
SELECT database, table, is_readonly, absolute_delay, queue_size
FROM system.replicas;
SELECT database, table, count() AS active_parts
FROM system.parts WHERE active GROUP BY database, table ORDER BY active_parts DESC;
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

大量 small parts 先調整批次寫入與 partition，而非無限制增 memory。Keeper 異常先檢查 quorum、連線與磁碟；不任意刪除 coordination metadata。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

寫入測試批次後比對 replica 數據、延遲與 query；另做備份還原，測量故障域損失後容量。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://clickhouse.com/docs/engines/table-engines/mergetree-family/replication)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
