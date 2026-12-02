# Azure Monitor Logs：Workspace、KQL 與 DCR

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| DCR | Data Collection Rule | Azure Monitor 資料收集規則。 | 定義來源與收集目的地。 |
| KQL | Kusto Query Language | Azure Monitor Logs 使用的 Kusto 查詢語言；其他產品也可能有同名縮寫。 | ContainerLogV2 查詢。 |
| Logs | Logs | 日誌；記錄事件及上下文。 | 查某筆請求的錯誤。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |
| Ingestion | Ingestion | 資料攝取；收集及寫入後端的流程。 | 監控寫入速率與失敗。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Azure 託管日誌及跨資源查詢。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Log Analytics workspace 保存資料；Data Collection Rule 控制支援的來源與收集。KQL 用於查詢。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Azure workload"]
  N1["AMA / DCR"]
  N2["Log Analytics"]
  N3["KQL"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

於獲准 sandbox 建立 workspace，設定 DCR、Azure Monitor Agent 或 AKS Container Insights；限制角色及保留。

### 操作指令／查詢範例

```bash
az account show
# 在 Logs 介面執行對應已收集資料的 KQL：
# ContainerLogV2 | take 20
```

## 4. 怎麼知道成功？

確認 workspace、table 是否存在；ContainerLogV2 需對應的 AKS 收集設定。

## 5. Kubernetes／容器部署方法

AKS 使用 Azure Monitor 官方整合與 managed identity；不使用 Docker 自行安裝雲端服務。

## 6. 維護、調校與排障

監控 ingestion latency、daily data volume、retention、query cost；DCR 過濾不必要欄位，遵守稽核需求。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://learn.microsoft.com/azure/azure-monitor/logs/log-analytics-overview)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
