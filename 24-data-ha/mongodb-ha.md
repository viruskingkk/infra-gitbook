# MongoDB HA：Replica Set、Election、Oplog 與備份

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
