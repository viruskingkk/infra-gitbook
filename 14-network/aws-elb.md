# AWS ELB / ALB / NLB：選型、Target Group 與 HA

> **學習目標：** AWS 託管流量分配。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

ELB 是服務家族；ALB 屬 L7 HTTP/HTTPS，NLB 屬 L4 TCP/TLS/UDP（依 listener 支援）。Classic Load Balancer 為舊型。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["ALB / NLB"]
  N2["Target group"]
  N3["EC2 / Pod"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

於 sandbox 依 AWS 官方 console 流程建立 VPC、跨 AZ subnets、target group、listener、security group 與健康檢查。注意建立資源會有費用。

### 操作指令／查詢範例

```bash
aws elbv2 describe-load-balancers
aws elbv2 describe-target-groups
```

## 4. 怎麼知道成功？

確認 account/region 與 target healthy；再以測試 URL 驗證。

## 5. Kubernetes／容器部署方法

EKS 使用 AWS Load Balancer Controller 等受支援整合；配置 IAM、Ingress/Service annotations、subnet tags，勿假設所有 Service 都創建 ALB。

## 6. 維護、調校與排障

監控 HealthyHostCount、TargetResponseTime、HTTP 5xx、LCU、cross-zone、idle timeout、draining；設 TLS、WAF 與限縮 SG。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.aws.amazon.com/elasticloadbalancing/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
