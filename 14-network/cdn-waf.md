# CDN、WAF、Origin 與流量保護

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
