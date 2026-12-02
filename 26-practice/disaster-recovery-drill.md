# DR 演練：以實際還原驗證 RTO / RPO

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| RTO | Recovery Time Objective | 復原時間目標；服務允許中斷多久。 | 例如希望 15 分鐘內恢復，並非實測結果。 |
| RPO | Recovery Point Objective | 復原點目標；可接受回復點與故障時間的差距。 | 5 分鐘 RPO 代表可接受至多約 5 分鐘的資料遺失窗口。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| Snapshot | Snapshot | 快照；保存某時間點的資料或資源狀態。 | 與來源同故障域的快照不一定是獨立備份。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 備份成功、雜湊一致及還原成功是三個不同驗收項。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

RTO 量測由指定中斷/演練起點到可用；RPO 量測恢復點相對中斷的資料差距。兩者目標由業務確定。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Backup"]
  N1["Independent storage"]
  N2["Isolated restore"]
  N3["Business check"]
  N4["RTO/RPO record"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

選擇 PostgreSQL 或 MySQL Lab，建立含 timestamp 及唯一 ID 的合成資料，備份後另外建立隔離 DB，再還原。不要覆寫原 DB。

### 操作範例

```bash
# PostgreSQL Lab：
docker compose exec -T db pg_dump -U lab -d lab -Fc > lab.dump
sha256sum lab.dump
# 在另一個已核准空白 DB 使用 pg_restore；依實際連線與帳號設定
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

記錄備份時間、還原起訖、最後成功交易與資料校驗。確認 credentials、依賴及應用版本相容。備份檔禁止公開。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

可獨立還原、功能測試通過、資料差距符合目標，並保留證據；未完成演練不得宣稱 DR 已驗證。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.postgresql.org/docs/current/backup.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
