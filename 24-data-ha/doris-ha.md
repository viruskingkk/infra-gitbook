# Apache Doris HA：FE、BE、Tablet、Compaction 與 Backup

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| FE | Frontend | Apache Doris 中負責元資料、查詢規劃及協調的元件。 | 此處不是一般網站前端。 |
| BE | Backend | Apache Doris 傳統部署中負責執行及儲存資料的元件。 | 存算分離架構需依版本區分。 |
| Tablet | Tablet | 分散式資料庫的資料分片儲存單位，定義依產品。 | Doris tablet 健康與副本。 |
| Compaction | Compaction | 整理及合併儲存資料的過程。 | Doris/LSM 類系統降低碎片等成本。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 傳統存算一體模式中 FE 負責 metadata 與調度，BE 執行查詢及儲存 tablet；存算分離模式不同。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

FE follower/observer 角色不同，選主需 quorum。Tablet replication、distribution、partition、load 與 compaction 共同決定穩定性。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["SQL / Load"]
  N1["FE leader / followers"]
  N2["BE tablet replicas"]
  N3["Backup repository"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先依官方相同版本建立 FE/BE Lab，再規劃跨故障域 FE/BE、replication、storage 與服務入口；避免混用不同版本 image。

### 操作範例

```sql
SHOW FRONTENDS;
SHOW BACKENDS;
SHOW PROC '/statistic';
-- 依權限與版本查看 SHOW LOAD; 及 query profile
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

檢查 tablet health、compaction backlog、磁碟、load failure、memory 與 query skew。擴容前確認均衡與 rebalance 資源；備份還原依部署模式及版本支援。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

以測試表和批次匯入驗證資料、查詢延遲、故障後容量及備份；不能僅依 FE Alive 標記為業務健康。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://doris.apache.org/docs/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
