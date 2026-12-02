# Prometheus、Grafana 與集中式 Logging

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
