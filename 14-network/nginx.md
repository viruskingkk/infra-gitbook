# Nginx：反向代理、TLS、WebSocket 與日誌

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| WebSocket | WebSocket | 持續雙向通訊協定，通常由 HTTP 握手升級。 | 即時互動或推送。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| Upstream | Upstream | 上游服務；代理將請求轉送的後端。 | Nginx upstream 可能是 API。 |
| L7 | Layer 7 / Application Layer | 應用層；理解應用協定與內容。 | ALB 依 HTTP host/path 路由。 |
| HTTP | Hypertext Transfer Protocol | 應用層請求與回應協定。 | 502、503、504 需追查產生層級。 |
| Ingress | Ingress | 入站流量；在 Kubernetes 也指 HTTP 路由資源。 | 依本文語境辨別一般入口或 K8s Ingress。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Web Server、L7 Proxy 與上游服務。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

反向代理代表服務端接收請求，轉送 upstream；與 forward proxy 不同。WebSocket 升級需正確 header 與 timeout。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["Nginx"]
  N2["Upstream A / B"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 Nginx reverse-proxy Compose Lab。前端 nginx 配置 upstream 及 proxy_pass，後端使用測試 web container。

**完整可複製練習配置：** [開啟 Lab](../19-labs/nginx.md)。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose exec proxy nginx -t
curl -I http://127.0.0.1:8080
```

## 4. 怎麼知道成功？

確認 200 回應、access log、upstream 連通；修改 config 後先 nginx -t，成功才 reload。

## 5. Kubernetes／容器部署方法

可部署為 Deployment/Service；Ingress Controller 與 Nginx 本體不同，需選維護且支援的 controller/Gateway 實作。

## 6. 維護、調校與排障

調整 worker_connections、proxy timeout、buffer、keepalive 需壓測；避免任意信任 X-Forwarded-For，設定可信 proxy 範圍。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://nginx.org/en/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
