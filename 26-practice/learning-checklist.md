# 新人 30 天學習與驗收清單

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Runbook | Runbook | 操作手冊；記載症狀、步驟、驗收與回復方法。 | 值班人員依手冊處理告警。 |
| Smoke Test | Smoke Test | 冒煙測試；快速確認部署後核心功能可用。 | HTTP 200 加上關鍵交易驗證。 |
| PoC | Proof of Concept | 概念驗證；用小規模測試確認技術可行性。 | 在採購專線前先驗證需求。 |
| CLI | Command-Line Interface | 命令列介面。 | kubectl、aws cli。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 以實際操作與排障成果衡量能力，不靠背誦工具名。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

每週一個可重現成果。只在隔離環境測試，使用虛構資料。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Week 1 basics"]
  N1["Week 2 containers / data"]
  N2["Week 3 CI / K8s"]
  N3["Week 4 incident / DR"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

第 1 週 Linux/Git/DNS；第 2 週 Docker Compose + DB + MQ；第 3 週 K8s + CI + monitoring；第 4 週事故排查、備份還原與安全基線。

### 操作範例

```bash
git status
docker compose config -q
kubectl config current-context
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

每個練習都寫目的、依賴、命令、預期輸出、實際輸出、風險、回復及未通過項目。可在 GitBook 持續更新筆記。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

驗收：能解釋架構、部署、定位故障、還原與權限控制；重要操作需經同儕 review。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://kubernetes.io/docs/tutorials/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
