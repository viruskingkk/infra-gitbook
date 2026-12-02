# Alertmanager：分組、路由、抑制與通知

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Silence | Silence | 暫時抑制符合條件的告警通知。 | 有到期時間，不等同修復。 |
| Inhibition | Inhibition | 依其他告警狀態抑制相關通知。 | 上游斷線時抑制重複下游通知。 |
| Metrics | Metrics | 指標；可量化的時間序列或數值。 | CPU、RPS、錯誤率。 |
| Alert | Alert | 告警；符合指定條件的事件。 | 附 severity、owner、runbook。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 將告警轉為可行動事件。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Alertmanager 處理 alerts 分組、去重、silence、inhibition 與通知；不是 metrics database。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Prometheus Rule"]
  N1["Alertmanager"]
  N2["Route / Group"]
  N3["Receiver"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方監控 Lab 的 alertmanager.yml。預設 receiver 不傳外部通知，先驗證路由，再接入經核准的 webhook/mail。

**完整可複製練習配置：** [開啟 Lab](../19-labs/monitoring.md)。

### 操作指令／查詢範例

```bash
curl -fsS http://127.0.0.1:9093/-/ready
# 在 Prometheus 查 Alerts，Alertmanager 查告警列表
```

## 4. 怎麼知道成功？

觸發測試 rule、確認分組及恢復。Silence 必須有到期時間與責任人。

## 5. Kubernetes／容器部署方法

透過 Prometheus Operator Alertmanager/AlertmanagerConfig 或相符 chart 配置 receiver secret；核對 CR selector。

## 6. 維護、調校與排障

避免 alert storm；以 severity、service、owner 分組，inhibition 抑制由上游中斷造成的重複告警。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://prometheus.io/docs/alerting/latest/alertmanager/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
