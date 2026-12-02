# 網路排查、HA 與 Load Balancing

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| LB | Load Balancer | 負載平衡器；將流量分配至後端。 | LB 本身也需要高可用。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| TTL | Time to Live | 存活時間；DNS 是快取期限，Redis 是 key 到期時間，IP 封包則是跳數限制。 | 調低 DNS TTL 不保證所有客戶立即更新。 |
| WebSocket | WebSocket | 持續雙向通訊協定，通常由 HTTP 握手升級。 | 即時互動或推送。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。



## HA 與 LB 是不同的設計目標

HA 透過冗餘、健康檢查及故障切換降低單點故障；LB 將流量分配至合適的後端。部署 LB 並不自然等同 HA：LB 本身、DNS、網路、資料庫與儲存仍可能成為單點。

```mermaid
graph TD
  U[Client] --> D[DNS / GSLB]
  D --> L1[LB A]
  D --> L2[LB B]
  L1 --> A[Application A]
  L2 --> B[Application B]
  A --> DB[Database HA]
  B --> DB
```

## 網頁速度與網路排查

```bash
getent ahosts example.com
ip route
ss -s
curl -sS -o /dev/null -w 'dns=%{time_namelookup} connect=%{time_connect} tls=%{time_appconnect} ttfb=%{time_starttransfer} total=%{time_total}
' https://example.com/
```

curl 指標為自請求開始的累計時間，並非獨立階段耗時；HTTPS 握手階段可依適用欄位差值分析。若走 Proxy 或重用連線，需另行確認測試條件。

## 實務設計重點

- Health check 應反映可服務狀態，避免把請求送往尚未就緒的節點。
- Connection draining 讓既有連線有時間結束；WebSocket 另訂重連策略。
- DNS TTL 不保證所有客戶立即更新，應保留雙站相容窗口。
- 跨站故障切換前檢查備援容量，避免切換後過載。

驗收：在核准的測試環境故障隔離一個節點，驗證流量、錯誤率、延遲及回復行為。
