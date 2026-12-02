# AWS CloudWatch Logs：Log Group、Insights 與保留

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Logs | Logs | 日誌；記錄事件及上下文。 | 查某筆請求的錯誤。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |
| Ingestion | Ingestion | 資料攝取；收集及寫入後端的流程。 | 監控寫入速率與失敗。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** AWS 託管日誌、IAM 與查詢。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Log group 設定 retention 及 access；Log stream 保存來源。Logs Insights 按掃描量與服務計價。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["AWS workload / Agent"]
  N1["Log Group / Stream"]
  N2["Logs Insights"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

於授權 AWS sandbox 建立測試 log group、設定短 retention 與最小權限 IAM；EC2 使用 CloudWatch Agent，EKS 依官方 add-on/collector。

### 操作指令／查詢範例

```bash
aws logs describe-log-groups --log-group-name-prefix /handbook/lab
# Logs Insights: fields @timestamp, @message | sort @timestamp desc | limit 20
```

## 4. 怎麼知道成功？

核對 AWS account、region、來源、時間與權限；只在 sandbox 執行查詢。

## 5. Kubernetes／容器部署方法

無需 Docker 安裝 CloudWatch Logs server；Kubernetes 配置支援的 agent/collector 及 workload identity。

## 6. 維護、調校與排障

控制 ingestion、retention、query scan、subscription destination 及敏感資料；設定預算告警。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/WhatIsCloudWatchLogs.html)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
