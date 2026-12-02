# Nginx：反向代理、TLS、WebSocket 與日誌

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
