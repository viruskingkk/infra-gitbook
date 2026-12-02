# MongoDB HA：Replica Set、Election、Oplog 與備份

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| Oplog | Operations log | MongoDB Replica Set 的變更操作日誌。 | oplog window 太短可能需 initial sync。 |
| Replica Set | Replica Set | MongoDB 的複寫成員組合。 | 選舉 primary，非資料分片本身。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| Primary | Primary | 主節點；依拓撲通常承擔主要寫入。 | 需防止雙 writer。 |
| Sharding | Sharding | 資料分片；將不同資料分散至多個儲存單位。 | 擴展容量與吞吐，增加跨分片複雜度。 |
| Write Concern | Write concern | MongoDB 寫入確認要求。 | majority 等設定影響耐久與延遲。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Replica Set 透過成員選舉維持 primary，write concern/read concern 影響耐久性與一致性。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

跨 AZ 部署與 voting member 配置須考慮多數決。多副本不是 sharding；oplog window 過短可能需要 initial sync。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["Replica Set Primary"]
  N2["Oplog"]
  N3["Secondary"]
  N4["Backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先完成 [MongoDB Lab](../19-labs/mongodb.md)。HA 另依官方 replica set 文件建立獨立成員、內部 keyfile/x.509、TLS 及各自 PVC；不要把 root 帳號給應用。

### 操作範例

```javascript
// 在授權 mongosh session
rs.status()
rs.printReplicationInfo()
db.serverStatus().connections
db.currentOp({active: true})
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

先檢查 election、replication lag、oplog、disk、WiredTiger、慢查詢與寫入 concern。避免強制 reconfig 當一般修復。備份使用對應拓撲支援的方法與一致性要求。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

寫入合成資料，核對選主前後成功寫入、client retry、備份還原。未經授權不得觸發正式 stepdown。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.mongodb.com/docs/manual/replication/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
