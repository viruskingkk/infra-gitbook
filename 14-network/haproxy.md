# HAProxy：TCP/HTTP LB、Health Check 與切換

> **學習目標：** L4/L7 流量管理。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

HAProxy frontend 接收連線，backend 定義平衡與健康檢查。TCP 模式不解析 HTTP；HTTP 模式可依路由與 header 分流。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["Frontend"]
  N2["Backend"]
  N3["Server A / B"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 HAProxy Compose Lab，內網兩個 backend，proxy 只綁 localhost。先驗證 haproxy.cfg。

**完整可複製練習配置：** [開啟 Lab](../19-labs/haproxy.md)。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose exec proxy haproxy -c -f /usr/local/etc/haproxy/haproxy.cfg
curl -I http://127.0.0.1:8080
```

## 4. 怎麼知道成功？

確認正常回應；在獨立 Lab 停止一個 backend，健康檢查移除後再次測試。

## 5. Kubernetes／容器部署方法

以 Deployment/Service 方式運行普通 proxy；HAProxy Kubernetes Ingress/Gateway 產品配置不同，依官方版本文件。

## 6. 維護、調校與排障

設定 connect/client/server timeout、maxconn、health check、connection draining，監控 queue、5xx、session、backend 狀態。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.haproxy.org/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
