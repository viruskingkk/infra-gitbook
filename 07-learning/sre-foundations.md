# SRE：SLI、SLO、SLA、Error Budget

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| SLO | Service Level Objective | 服務水準目標；對 SLI 設定的內部目標。 | 月成功率 99.9%。 |
| SLI | Service Level Indicator | 服務水準指標；實際量測的可靠性數值。 | 有效請求成功率。 |
| SLA | Service Level Agreement | 服務水準協議；與客戶約定的承諾及條件。 | 違約可能有補償，依合約。 |
| Error Budget | Error Budget | 錯誤預算；在 SLO 內容許的失敗量。 | 99.9% 請求型 SLO 容許 0.1% 有效請求失敗。 |
| MTTR | Mean Time to Recovery / Repair | 平均復原或修復時間；需先定義計算起訖。 | 統計多次事故，不將單次成果當平均值。 |
| SRE | Site Reliability Engineering | 網站可靠性工程；以軟體工程方法提升服務可靠性。 | 用 SLO 衡量使用者體驗。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 以使用者體驗衡量可靠性。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

SLI 是量測值，例如有效請求成功率；SLO 是內部目標；SLA 是與客戶的承諾。99.9% 時間型月 SLO 在30天約有43.2分鐘預算，但請求型 SLO 應以請求量計算。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["User journey"]
  N1["SLI"]
  N2["SLO"]
  N3["Error budget"]
  N4["Action"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

先定義有效請求、成功條件、量測窗口及排除條件，再建立 dashboard 和 burn-rate alert。

### 操作指令／查詢範例

```bash
sum(rate(http_requests_total{status!~"5.."}[5m])) / sum(rate(http_requests_total[5m]))
```

## 4. 怎麼知道成功？

確認 metric 名稱、分母與業務成功的定義；低流量時不能把 NaN 當成成功。

## 5. Kubernetes／容器部署方法

透過 ServiceMonitor 或適用的 scrape 設定收集指標；SLO 告警與 pod restart 告警分開。

## 6. 維護、調校與排障

Error budget 消耗過快時優先改善可靠性；共同制定發布限制，不以單次故障直接承諾 100% 可用。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://sre.google/workbook/implementing-slos/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
