# 故障演練：資料庫慢查詢與 MQ 積壓

> **學習目標：** MQ lag 是症狀，可能是 consumer 或下游 DB 容量不足。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

如果輸入 1000 msg/s、有效消費 800 msg/s，backlog 每秒增加約 200 筆（假設穩定且無其他流量）。擴 consumer 前要確認 partition/queue 並行及 DB capacity。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Producer rate"]
  N1["Broker backlog"]
  N2["Consumer"]
  N3["DB / API"]
  N4["ACK"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

使用虛構數據計算 backlog：初始 6000，輸入 1000/s，消費 800/s，60 秒後 18000；若輸入降到 500/s、消費維持 800/s，約 60 秒可清空。

### 操作範例

```bash
python3 -c 'print(6000+(1000-800)*60)'
# RabbitMQ/Kafka：用對應官方管理 CLI 查 ready/unacked 或 lag
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

先查 consumer error、DB lock/slow query、pool、I/O、partition skew；禁止直接刪訊息或跳過 offset 作為清 backlog 的一般方法。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

以合成監控記錄 rate、lag、latency、error、DB capacity，證明改善後 backlog 可持續下降且交易正確。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://sre.google/workbook/monitoring/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
