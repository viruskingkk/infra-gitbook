# TiDB、TiKV、PD、TiCDC：叢集與同步故障

> **學習目標：** TiDB SQL 層、TiKV region/Raft、PD 與 TiCDC 分別有不同瓶頸。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

TiKV region leader、PD 調度與 TiCDC checkpoint/resolved timestamp 反映不同狀態。CDC 不是備份，BR 還原與 changefeed 的相容性有版本限制。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["SQL"]
  N1["TiDB"]
  N2["TiKV Raft"]
  N3["TiCDC changefeed"]
  N4["Downstream"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

使用 TiUP playground 或官方隔離測試叢集，先驗證 SQL 與 dashboard。另依對應 release 安裝 TiCDC，選測試 downstream 並核對 sink schema/權限。

### 操作範例

```bash
tiup cluster list
# 先核對實際 cluster 與版本後：tiup cluster display <lab-cluster>
# 使用對應 TiCDC CLI 版本查 changefeed list/query
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

Lag 先區分 upstream resolved、capture、sink、下游慢查詢與 DDL。不可未查原因就重啟全部元件或重建 changefeed。BR 依官方版本規劃全量/增量與恢復點。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

建立合成交易、核對 checkpoint、上下游筆數與業務校驗；演練 sink 暫停及恢復。保留證據後再決定重試。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.pingcap.com/tidb/stable/ticdc-overview/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
