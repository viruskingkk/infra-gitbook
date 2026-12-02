# Grafana：Dashboard、Datasource 與告警

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Dashboard | Dashboard | 儀表板；整合視覺化指標與查詢。 | 顯示服務健康與趨勢。 |
| Datasource | Data source | 資料來源；提供 Grafana 等工具查詢的後端。 | Prometheus 或 Loki。 |
| SRE | Site Reliability Engineering | 網站可靠性工程；以軟體工程方法提升服務可靠性。 | 用 SLO 衡量使用者體驗。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 跨資料來源可視化與 SRE Dashboard。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Grafana 是查詢與呈現層，不自動保存所有原始指標；需接入 Prometheus、Loki 或其他 datasource。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Metrics / Logs / DB"]
  N1["Datasource"]
  N2["Dashboard"]
  N3["Alert"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方監控 Compose Lab，Grafana localhost:3000；使用 LAB_PASSWORD 作初始 admin，將 Prometheus URL 設為 http://prometheus:9090。

**完整可複製練習配置：** [開啟 Lab](../19-labs/monitoring.md)。

### 操作指令／查詢範例

```bash
curl -fsS http://127.0.0.1:3000/api/health
```

## 4. 怎麼知道成功？

登入後新增 Prometheus datasource，Dashboard 以 up 查詢驗證；注意容器內 localhost 指向自己。

## 5. Kubernetes／容器部署方法

用維護中的 chart/Operator，配置持久化或外部 DB、SSO、datasource/dashboard provisioning 與 secret。

## 6. 維護、調校與排障

控制 dashboard query 範圍、refresh、ACL 與資料來源權限；匯出 dashboard JSON 版本管理。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://grafana.com/docs/grafana/latest/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
