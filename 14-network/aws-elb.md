# AWS ELB / ALB / NLB：選型、Target Group 與 HA

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| AWS | Amazon Web Services | Amazon 的公有雲平台。 | EC2、EKS、S3。 |
| ALB | Application Load Balancer | 應用層負載平衡器，AWS 產品以 HTTP/HTTPS 為主。 | 依 host/path 分流。 |
| ELB | Elastic Load Balancing | AWS 負載平衡服務家族。 | 包含 ALB、NLB 等。 |
| NLB | Network Load Balancer | 網路層級的負載平衡產品，AWS NLB 主要處理 L4。 | TCP/TLS/UDP 依 listener 支援。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| HTTP | Hypertext Transfer Protocol | 應用層請求與回應協定。 | 502、503、504 需追查產生層級。 |
| Region | Region | 雲端地理區域；服務可用性與費用依區域。 | 選接近客戶且符合資料要求的區域。 |
| AZ | Availability Zone | 可用區；區域內的故障域，隔離方式依平台。 | 兩台 VM 分散至不同 AZ。 |
| VPC | Virtual Private Cloud | 虛擬私有雲網路；隔離雲端資源的邏輯網路。 | AWS VPC 是 regional，GCP VPC 是 global。 |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| L4 | Layer 4 / Transport Layer | 傳輸層；TCP/UDP 提供端點間傳輸。 | NLB 依連線資訊轉送。 |
| L7 | Layer 7 / Application Layer | 應用層；理解應用協定與內容。 | ALB 依 HTTP host/path 路由。 |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| UDP | User Datagram Protocol | 無連線的資料報協定，不保證傳遞或順序。 | 常見 DNS 查詢。 |
| SG | Security Group | 安全群組；雲端資源的流量規則，常為有狀態。 | 只允許 LB 到 App 的 8080。 |
| IAM | Identity and Access Management | 身分與存取管理；控制誰能對哪些資源做哪些操作。 | 限制 CI 帳號權限。 |
| Ingress | Ingress | 入站流量；在 Kubernetes 也指 HTTP 路由資源。 | 依本文語境辨別一般入口或 K8s Ingress。 |
| WAF | Web Application Firewall | Web 應用防火牆；依 HTTP 規則或訊號防護。 | 不是所有 DDoS 或應用漏洞的替代方案。 |
| EKS | Elastic Kubernetes Service | AWS 託管 Kubernetes。 | 控制平面由 AWS 管理。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
