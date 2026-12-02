# HAProxy：TCP/HTTP LB、Health Check 與切換

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| LB | Load Balancer | 負載平衡器；將流量分配至後端。 | LB 本身也需要高可用。 |
| L4 | Layer 4 / Transport Layer | 傳輸層；TCP/UDP 提供端點間傳輸。 | NLB 依連線資訊轉送。 |
| L7 | Layer 7 / Application Layer | 應用層；理解應用協定與內容。 | ALB 依 HTTP host/path 路由。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| HTTP | Hypertext Transfer Protocol | 應用層請求與回應協定。 | 502、503、504 需追查產生層級。 |
| Ingress | Ingress | 入站流量；在 Kubernetes 也指 HTTP 路由資源。 | 依本文語境辨別一般入口或 K8s Ingress。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
