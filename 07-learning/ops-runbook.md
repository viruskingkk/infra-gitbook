# OPS 日常、值班、交接與變更管理

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| OPS | Operations | 維運；維持服務正常運作的日常工作。 | 巡檢、值班、變更及事故處理。 |
| Runbook | Runbook | 操作手冊；記載症狀、步驟、驗收與回復方法。 | 值班人員依手冊處理告警。 |
| Pipeline | Pipeline | 工作流水線；依條件執行一系列任務。 | GitLab validate→deploy。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 日常巡檢、事件分級、變更與交接。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

營運人員確保服務狀態透明；區分告警、事件、問題與變更。重大事件須明確指定指揮人及通報節點。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Shift handoff"]
  N1["Health check"]
  N2["Ticket"]
  N3["Action"]
  N4["Verification"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

建立值班清單：監控、備份、容量、證書、失敗任務及待辦 ticket。每項作業寫明 owner、權限、停止條件及驗收。

### 操作指令／查詢範例

```bash
systemctl --failed
journalctl -p err --since today --no-pager
df -hT
```

## 4. 怎麼知道成功？

交接包含影響、已知／未知、已採取措施、下一步及責任人；避免交接只貼長段 log。

## 5. Kubernetes／容器部署方法

使用唯讀 RBAC 觀察 Pod、Event、Service 與 rollout；授權變更走審核及 pipeline。

## 6. 維護、調校與排障

將高頻 runbook 自動化；每週複盤重複告警；避免未經授權重啟及批次修補。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://sre.google/workbook/incident-response/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
