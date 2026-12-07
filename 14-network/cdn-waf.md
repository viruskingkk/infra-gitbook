# CDN、WAF、Origin 與流量保護

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Origin | Origin server | 來源站；提供原始內容或應用回應的服務。 | 限制只能由核准 CDN/Proxy 存取。 |
| CDN | Content Delivery Network | 內容傳遞網路；讓可快取內容靠近使用者。 | 靜態網站資源加速。 |
| WAF | Web Application Firewall | Web 應用防火牆；依 HTTP 規則或訊號防護。 | 不是所有 DDoS 或應用漏洞的替代方案。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| Ingress | Ingress | 入站流量；在 Kubernetes 也指 HTTP 路由資源。 | 依本文語境辨別一般入口或 K8s Ingress。 |
| WebSocket | WebSocket | 持續雙向通訊協定，通常由 HTTP 握手升級。 | 即時互動或推送。 |
| HTTP | Hypertext Transfer Protocol | 應用層請求與回應協定。 | 502、503、504 需追查產生層級。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 快取、邊緣防禦、TLS 與來源隔離。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

CDN 快取靜態或可快取內容；WAF 依規則分析 HTTP；Origin 仍需存取限制。動態登入、交易、個資不可不加區分快取。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["CDN / WAF"]
  N2["Origin LB"]
  N3["Service"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

以個人測試站點選擇 Cloudflare 或 CloudFront，先驗證 DNS、TLS、cache key、origin policy。啟用前確認費用及回切。

### 操作指令／查詢範例

```bash
curl -I https://example.com
```

## 4. 怎麼知道成功？

檢查 Cache-Control、Age、Via 或供應商標頭（依配置）；驗證登入、支付與 WebSocket 不被錯誤快取。

## 5. Kubernetes／容器部署方法

Ingress/Gateway 為來源入口；配置可信代理、TLS 與僅授權來源的 origin protection，避免繞過 CDN/WAF。

## 6. 維護、調校與排障

監控 cache hit、origin load、4xx/5xx、false positive；使用分級限流、行為與日誌交叉驗證，避免僅靠 IP 封鎖。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://developers.cloudflare.com/fundamentals/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 互動動畫與故障演練

### CDN Cache Hit / Miss

![CDN Cache Hit / Miss](../.gitbook/assets/lab-cdn.svg)

[開啟互動播放器：CDN Cache Hit / Miss](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#cdn) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** Cache Hit：有效物件可由 Edge 直接回應，不需回源；個人化內容仍須依正確快取政策處理。
