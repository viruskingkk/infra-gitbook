# Google Cloud Logging：Log Router 與 Logs Explorer

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Logs | Logs | 日誌；記錄事件及上下文。 | 查某筆請求的錯誤。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** GCP 託管日誌、bucket、sink。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Cloud Logging 接收 GCP 與外部支援來源；Log Router 依規則分流，bucket 保存日誌。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["GCP workload"]
  N1["Log Router"]
  N2["Log bucket / Sink"]
  N3["Logs Explorer"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

選擇 sandbox project，啟用對應服務與最小權限。GCE 使用 Ops Agent，GKE 使用平台支援 logging；先使用測試紀錄。

### 操作指令／查詢範例

```bash
gcloud config get-value project
gcloud logging read 'resource.type="gce_instance"' --limit=10 --format=json
```

## 4. 怎麼知道成功？

確認 project、resource.type、時間與 logName；查詢可能涉及費用與敏感資料。

## 5. Kubernetes／容器部署方法

GKE 用平台 logging 或核准 collector；不部署自製 Cloud Logging server。Workload Identity 依平台官方方式設定。

## 6. 維護、調校與排障

設計 log exclusion、bucket retention、sink 與 IAM；避免高量低價值日誌及敏感內容。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://cloud.google.com/logging/docs)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
