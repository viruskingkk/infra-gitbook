# Prometheus、Grafana 與集中式 Logging

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Metrics | Metrics | 指標；把系統狀態量化成數字或時間序列。 | CPU、錯誤率與請求數。 |
| Logs | Logs | 日誌；記錄事件與上下文。 | 從 request ID 找特定錯誤。 |
| Traces | Distributed traces | 分散式追蹤；記錄請求跨服務的執行路徑。 | 找出 API→DB 的耗時。 |
| SRE | Site Reliability Engineering | 網站可靠性工程；以軟體工程方法提升服務可靠性。 | 用 SLO 衡量使用者體驗。 |
| SLI | Service Level Indicator | 服務水準指標；實際量測的可靠性數值。 | 有效請求成功率。 |
| SLO | Service Level Objective | 服務水準目標；對 SLI 設定的內部目標。 | 月成功率 99.9%。 |
| Runbook | Runbook | 操作手冊；記載症狀、步驟、驗收與回復方法。 | 值班人員依手冊處理告警。 |
| I/O | Input / Output | 輸入輸出；例如磁碟讀寫及網路傳輸。 | 磁碟延遲可能拖慢 DB。 |
| CPU | Central Processing Unit | 中央處理器；執行程式指令。 | 高 CPU 需找出實際程序。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


## 觀測性不是堆疊工具

過去曾使用 Zabbix、Prometheus、Grafana、ELK、Loki 等工具，建立主機、容器、資料庫及中介件監控。告警的價值在於縮短定位時間與降低業務影響，而不是告警數量。

```mermaid
graph TD
  S[Services / Hosts / K8s] --> M[Metrics]
  S --> L[Logs]
  S --> T[Traces if instrumented]
  M --> G[Grafana / Alerting]
  L --> G
  T --> G
```

## 優先觀察四大訊號

- Latency：P95/P99 分位延遲。
- Traffic：請求率、交易率。
- Errors：服務錯誤與業務失敗。
- Saturation：CPU、記憶體、連線池、I/O、Queue backlog。

假設應用暴露對應的 Prometheus counter，可使用以下範例；實際 metric 與 label 依 exporter 而定。

```promql
sum(rate(http_requests_total{status=~"5.."}[5m]))
/
sum(rate(http_requests_total[5m]))
```

低流量或分母為零須另做處理；比例與流量一起觀察，不能單看百分比。Log 設置 retention、敏感資訊過濾與來源篩選，不收集不必要的客戶資料。

## 告警驗收

每個告警需有 owner、severity、業務影響、Runbook、去重及升級路徑；在測試環境驗證告警產生、通知、恢復與關閉。
