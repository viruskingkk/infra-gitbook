# 資安事故、WAF 與異常流量應變

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| JA3 | JA3 TLS fingerprint | 由 TLS ClientHello 特徵建立的指紋；是風險訊號而非身分證明。 | 搭配 request header、行為與日誌。 |
| WAF | Web Application Firewall | Web 應用防火牆。 | 過濾或限制可疑 HTTP 請求。 |
| SOC | Security Operations Center | 資安營運中心。 | 事件監控、分級、調查及應變。 |
| Pod | Pod | Kubernetes 最小調度單位，可含一個或多個容器。 | 同 Pod 容器共享網路 namespace。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 風險分級、隔離、保全、復原。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

JA3/TLS fingerprint、header、IP、行為與日誌需要交叉確認；單一訊號不能證明攻擊者身份。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Detect"]
  N1["Triage"]
  N2["Contain"]
  N3["Preserve"]
  N4["Recover"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

建立授權 Lab 的 WAF/限流測試與事件通報模板；使用合成流量，不攻擊真實服務。

### 操作指令／查詢範例

```bash
journalctl --since '15 minutes ago' --no-pager
# 在獲准環境查閱 WAF / access log 與 request ID
```

## 4. 怎麼知道成功？

確認影響範圍、保留時間與證據、權責人；避免在公開筆記貼出原始個資或 token。

## 5. Kubernetes／容器部署方法

限制 workload egress/ingress，維護可稽核的 security events，受控隔離而非任意刪除 Pod/資料。

## 6. 維護、調校與排障

將限流、origin protection、憑證輪替與事件演練納入 runbook；重大資安事件與 SOC、法遵協作。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.cisa.gov/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
