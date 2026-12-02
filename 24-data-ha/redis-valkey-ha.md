# Redis / Valkey HA：Replication、Sentinel、Cluster 與 Eviction

> **學習目標：** Redis/Valkey 的主從、Sentinel 與 Cluster 為不同拓撲。Sentinel 負責非 Cluster 模式的監控/切換，Cluster 提供分片。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

非同步複寫故障時可能丟失已確認寫入；Sentinel quorum 與選主多數票不同。Cluster client 需支援 slot routing。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["Sentinel discovery / Cluster routing"]
  N2["Primary"]
  N3["Replica"]
  N4["Persistence"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先完成 [Redis](../19-labs/redis.md) 或 [Valkey](../19-labs/valkey.md) Lab。HA 練習另建獨立 primary/replica、三個 Sentinel（或 Cluster 拓撲），先配置認證、TLS、hostname、announce address 與持久卷。

### 操作範例

```bash
# 使用對應 redis-cli / valkey-cli 及獲准認證
redis-cli --askpass INFO replication
redis-cli --askpass INFO memory
redis-cli --askpass INFO persistence
# Sentinel endpoint：SENTINEL MASTER <lab-master>
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

查 lag、role、connected replicas、evictions、AOF/RDB status、memory fragmentation。切換前確認 client 重連與舊 writer 隔離；不使用 FLUSHALL 做排障。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

以合成 key 驗證 TTL、備份、切換、資料損失及重連；確認 replica 並非獨立備份。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://redis.io/docs/latest/operate/oss_and_stack/management/sentinel/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
