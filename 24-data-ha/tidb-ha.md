# TiDB、TiKV、PD、TiCDC：叢集與同步故障

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| TiCDC | TiDB Change Data Capture | TiDB 的 CDC 元件。 | 觀察 checkpoint 與下游延遲。 |
| TiKV | TiKV | TiDB 的分散式交易型鍵值儲存元件。 | 以 Region 及 Raft 維護資料。 |
| PD | Placement Driver | TiDB 叢集中的中繼資料及排程元件。 | 管理 Region 分布等。 |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| Checkpoint | Checkpoint | 檢查點；記錄可恢復或處理進度，依產品而異。 | SQLite WAL checkpoint 與 TiCDC checkpoint 不同。 |
| CDC | Change Data Capture | 變更資料擷取；把來源資料變更傳至下游。 | TiCDC 同步至分析或其他 DB。 |
| Raft | Raft consensus algorithm | 分散式共識演算法；以 leader、投票與日誌複製維持一致性。 | TiKV、etcd 等使用相關實作。 |
| Schema | Database schema | 資料庫結構；表、欄位、索引等定義。 | 版本發布需驗證 schema 相容性。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
