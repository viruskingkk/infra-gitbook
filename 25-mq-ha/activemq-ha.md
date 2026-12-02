# ActiveMQ Classic / Artemis HA、JMS、Store 與重送

> **學習目標：** Classic 與 Artemis 不共用 HA 設定；須先確定產品、版本及 persistence/replication 模式。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

JMS ack、transaction、redelivery 與 broker persistence 相互影響。Shared store HA 依儲存鎖定及故障域，replication HA 則依產品配置。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["JMS client"]
  N1["Active broker"]
  N2["Persistent store / Replica"]
  N3["Consumer"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在隔離環境依所選 broker 官方版本建立單節點，測試 persistent message；多節點 HA 使用官方 shared-store/replication 或適用 Classic 拓撲。

### 操作範例

```bash
docker compose ps
docker compose logs --tail 100
# 使用該產品官方管理 UI / CLI 查 queue、consumer、store
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

先分辨 store full、consumer lag、redelivery loop 與 failover connection。禁止未核准刪除 journal、reset store 或 purge queue。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

測試 producer/consumer 斷線、重連與已確認訊息；驗證 DLQ、重送及重複處理。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://activemq.apache.org/components/artemis/documentation/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
