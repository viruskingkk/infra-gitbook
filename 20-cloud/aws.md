# AWS：EC2、VPC、EKS、S3 與 IAM

## 閱讀前：專業名詞與縮寫解說

英文原名、中文解釋及使用情境如下；指令與參數保留原文。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| VPC | Virtual Private Cloud | 虛擬私有雲網路；隔離雲端資源的邏輯網路。 | AWS VPC 是 regional，GCP VPC 是 global。 |
| EKS | Elastic Kubernetes Service | AWS 託管 Kubernetes。 | 控制平面由 AWS 管理。 |
| EC2 | Elastic Compute Cloud | AWS 虛擬機服務。 | 建立 Linux 或 Windows VM。 |
| AWS | Amazon Web Services | Amazon 的公有雲平台。 | EC2、EKS、S3。 |
| S3 | Simple Storage Service | AWS 物件儲存。 | 備份、靜態檔案。 |
| IAM | Identity and Access Management | 身分與存取管理；控制誰能對哪些資源做哪些操作。 | 限制 CI 帳號權限。 |
| DX | Direct Connect | AWS 的專線接入服務簡稱。 | IDC 經 VIF 接到 AWS 私網。 |
| VIF | Virtual Interface | 虛擬介面；AWS Direct Connect 或其他平台的邏輯連線元件。 | Private VIF 與 Transit VIF 用途不同。 |
| AZ | Availability Zone | 可用區；區域內的故障域，隔離方式依平台。 | 兩台 VM 分散至不同 AZ。 |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| SG | Security Group | 安全群組；雲端資源的流量規則，常為有狀態。 | 只允許 LB 到 App 的 8080。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| Region | Region | 雲端地理區域；服務可用性與費用依區域。 | 選接近客戶且符合資料要求的區域。 |
| VPN | Virtual Private Network | 虛擬私人網路；透過邏輯通道連接網路或用戶。 | Site-to-Site IPsec VPN 連接 IDC。 |
| Prefix | Network prefix | 網路前綴；表示一段可路由的 IP 範圍。 | 10.10.0.0/16。 |
| EBS | Elastic Block Store | AWS 區塊儲存。 | EC2 磁碟。 |
| NAT | Network Address Translation | 網路位址轉換；改寫封包 IP 等資訊。 | 私有 VM 經 NAT 連外。 |
| NACL | Network Access Control List | 網路存取控制清單；AWS NACL 為無狀態 subnet 規則。 | 須同時核對請求及回程。 |
| CE | Customer Edge | 企業端邊界路由設備。 | IDC 的專線交接路由器。 |
| TGW | Transit Gateway | AWS 的網路轉送中樞。 | 集中連接多個 VPC 及地端。 |
| LB | Load Balancer | 負載平衡器；將流量分配至後端。 | LB 本身也需要高可用。 |
| ALB | Application Load Balancer | 應用層負載平衡器，AWS 產品以 HTTP/HTTPS 為主。 | 依 host/path 分流。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| RDS | Relational Database Service | AWS 託管關聯式資料庫。 | PostgreSQL、MySQL 等。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** AWS 資源以帳戶、region 與 AZ 組織。EC2/EBS 提供運算及區塊儲存，S3 為物件儲存，EKS 提供託管 Kubernetes 控制平面。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

先辨識 public/private subnet 的 route、Internet Gateway 與 NAT 角色；Security Group 為有狀態規則，NACL 為無狀態。Pod 身分與 node 身分應分離。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["IAM"]
  N1["VPC / Subnet"]
  N2["EC2 / EKS"]
  N3["ALB / RDS / S3"]
  N4["CloudWatch"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在授權 sandbox 安裝 AWS CLI v2，使用 SSO 或短效身份登入，核對 region；以 console 或 Terraform plan 審查 EC2/EKS、VPC、SG、EBS、S3 與費用後才建立。

### 操作範例

```bash
aws sts get-caller-identity
aws configure list
aws ec2 describe-instances --region ap-southeast-1 --query 'Reservations[].Instances[].InstanceId'
aws eks list-clusters --region ap-southeast-1
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

EKS 排障先比對控制平面權限、node role、CNI IP、CoreDNS、CSI、LB health 和 Pod identity。避免公開 API endpoint 或 bucket；依實際需求限制。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認正確帳戶、region、叢集存取、跨 AZ 容量、備份及成本；讀取的帳戶資訊不得公開。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.aws.amazon.com/cli/latest/reference/eks/list-clusters.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 7. 從零建立企業私有網路及服務

本節是 Console 建置與驗收順序，不是無條件執行的自動部署腳本。雲端資源可能收費；先核對帳戶、區域、配額、價格與核准範圍。

架構順序：IAM Identity Center → SSO profile → VPC → Subnets/route tables → EC2/EKS → ALB/RDS。

1. 建立 VPC（例如 10.10.0.0/16）及兩個 AZ 的公開入口、私有應用、資料庫 subnet。公開 route 指向 IGW；私有 app 依需求使用 NAT/VPC endpoint；DB 不配置不必要的 Internet default route。
2. EC2 選擇已核准 AMI、instance type、EBS 加密與 instance role；優先使用 Systems Manager 或私有管理通道，避免公開 SSH。ALB 的 target SG 僅接受指定 LB SG。
3. EKS 建立控制平面、node group、CNI/CSI/CoreDNS 與 private endpoint 存取；應用使用 Pod Identity 或 IRSA（依支援方式），不要用 node role 共用全部權限。
4. RDS 選擇私有 DB subnet group、加密、backup window、Multi-AZ 選項；S3 使用 Block Public Access、bucket policy、版本與 lifecycle。

### 唯讀資源清冊與網路檢查

```bash
aws ec2 describe-vpcs --region ap-southeast-1
aws ec2 describe-subnets --region ap-southeast-1
aws ec2 describe-route-tables --region ap-southeast-1
aws elbv2 describe-load-balancers --region ap-southeast-1
aws directconnect describe-connections --region ap-southeast-1
aws directconnect describe-virtual-interfaces --region ap-southeast-1
aws ec2 describe-transit-gateway-attachments --region ap-southeast-1
```

CLI 需官方安裝、登入與適當 read-only 權限；LAB 名稱需替換。未執行建立或刪除雲資源。

## 8. Direct Connect：地端 IDC 專線接入

```mermaid
flowchart LR
  A["IDC private LAN"] --> B["Firewall / CE router"]
  B --> C["Carrier circuit A / B"]
  C --> D["Direct Connect edge"]
  D --> E["Cloud routing gateway / hub"]
  E --> F["Private VPC / VNet"]
  B -.-> V["Independent VPN"]
  V -.-> E
```

1. 與電信商或 DX partner 訂 Dedicated/Hosted connection，確認接入 location、頻寬及交接文件，完成 physical connection 驗收。
2. 單一 VPC 可評估 Private VIF 接 VGW 或 DX Gateway；多 VPC hub 使用 Transit VIF → DX Gateway → Transit Gateway，核對支援關聯及 allowed prefixes。Public VIF 用於 AWS public service prefix，不等同 VPC 私有接入。
3. 建立 VIF 的 VLAN、雙端 BGP IP、ASN 與認證，依下載的路由器配置與企業標準設定 CE。確認 BGP、TGW attachment、association/propagation 與各 VPC route table 回程。
4. 第二條獨立 DX 或 Site-to-Site VPN 備援；檢查 route priority、prefix 長度及雙向流量。Private IP VPN over DX transit VIF 是加密方案，與獨立 Internet VPN 備援不同。

### 驗收與故障排查

Direct Connect BGP up 但 app 不通：先查 DX Gateway allowed prefixes、TGW route table、VPC subnet return route、SG/NACL、CE prefix filter。EKS 額外查 Pod SNAT 與 VPC CNI IP 用量。

先比對 route received/advertised、實際 forwarding table、回程、DNS、TCP 與 TLS，再執行業務 smoke test。專線未必加密，必要時採 TLS 或產品支援的 IPsec/MACsec。記錄電路 ID、主備路由、吞吐及 failover 實測時間（內部資料不要公開）。

- [完整混合雲專線與 BGP 實戰手冊](hybrid-network.md)
- [官方專線設定文件](https://docs.aws.amazon.com/directconnect/latest/UserGuide/WorkingWithVirtualInterfaces.html)
- [多雲選型、IPAM 與成本](multi-cloud.md)

**驗證狀態：** 官方文件與參考步驟已整理，未在本次工作實際開通電路或建立雲端服務。
