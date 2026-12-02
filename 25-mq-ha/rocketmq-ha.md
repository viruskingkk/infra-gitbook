# RocketMQ Production：Broker 複寫、Proxy、Retry 與 DLQ

> **學習目標：** RocketMQ 的 HA 與 controller/DLedger 等模式需依所選 release；不能把所有配置混用。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Topic、queue、consumer group、retry、DLQ 與 store replication 各有角色。順序通常按特定 queue 或 message group，而非整個 topic。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["NameServer / routing"]
  N1["Producer / Proxy"]
  N2["Broker store / replicas"]
  N3["Consumer"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

依官方 Docker quickstart 先測試收發；進階依 release HA 文件建立獨立 NameServer、broker、controller/replication 及 Proxy（若使用），保存對應配置。

### 操作範例

```bash
# 在獲准 Lab，用對應版本的 mqadmin
sh bin/mqadmin clusterList -n localhost:9876
sh bin/mqadmin consumerProgress -n localhost:9876 -g demo-group
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

先查 route、broker availability、commitlog disk、flush/replication、consumer backlog 與 retry。不要未確認訊息影響就 reset offset 或刪除 store。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

演練 broker failure、已確認訊息、consumer 重連、DLQ 與資料一致性；核對版本專屬 HA 機制。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://rocketmq.apache.org/docs/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
