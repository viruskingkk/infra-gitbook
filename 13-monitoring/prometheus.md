# Prometheus：Metrics、PromQL 與 Alert Rules

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Metrics | Metrics | 指標；可量化的時間序列或數值。 | CPU、RPS、錯誤率。 |
| PromQL | Prometheus Query Language | Prometheus 指標查詢語言。 | rate(counter[5m])。 |
| Alert | Alert | 告警；符合指定條件的事件。 | 附 severity、owner、runbook。 |
| Scrape | Scrape | Prometheus 定期向端點拉取指標。 | target UP 代表抓取成功，不代表業務健康。 |
| Exporter | Exporter | 將系統指標轉為監控可讀格式的元件。 | node exporter。 |
| TSDB | Time Series Database | 時序資料庫；保存帶時間戳的指標。 | Prometheus 本機儲存。 |
| Counter | Counter | 單調增加的指標，程序重啟等情形可重設。 | HTTP request count。 |
| Gauge | Gauge | 可升可降的指標。 | 記憶體使用量、queue depth。 |
| Histogram | Histogram | 以分桶等方式記錄觀測值分布。 | 估算 request latency 分位數。 |
| Cardinality | Cardinality | 基數；不同 label 組合或值的數量。 | 使用 user ID 當 label 可能造成資源爆量。 |
| Label | Label | 標籤；用於識別、篩選或分組，語意依系統。 | service/env 適合作監控標籤。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 拉取式時序資料、告警規則。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Prometheus 定期 scrape metrics；counter/gauge/histogram 各有用途。PromQL 聚合應注意 label 及分母。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Exporter / App"]
  N1["Prometheus scrape"]
  N2["TSDB"]
  N3["Rule evaluation"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 Prometheus Compose Lab，設定 scrape 自身或 node exporter；開啟 localhost:9090。

**完整可複製練習配置：** [開啟 Lab](../19-labs/monitoring.md)。

### 操作指令／查詢範例

```bash
curl -fsS http://127.0.0.1:9090/-/ready
# Web UI: up
# rate(prometheus_http_requests_total[5m])
```

## 4. 怎麼知道成功？

Targets UP；測試 query 與告警規則。不同版本 metric 名稱可能不同。

## 5. Kubernetes／容器部署方法

採 Prometheus Operator/kube-prometheus-stack（維護中的 chart），ServiceMonitor/PodMonitor 配合 selector 與 RBAC。

## 6. 維護、調校與排障

監控 cardinality、samples、scrape duration、TSDB disk；設定 retention、remote write、recording rules 及資源。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://prometheus.io/docs/introduction/overview/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 互動動畫與故障演練

### Prometheus 告警處理

![Prometheus 告警處理](../.gitbook/assets/lab-monitor.svg)

[開啟互動播放器：Prometheus 告警處理](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#monitor) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** Scrape 失敗：檢查 target、網路與 exporter；可用 up 指標告警，但通知本身不等於故障根因。
