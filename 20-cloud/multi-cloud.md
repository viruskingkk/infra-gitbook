# 六大公有雲選型與共用架構

## 閱讀前：專業名詞與縮寫解說

英文原名、中文解釋及使用情境如下；指令與參數保留原文。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| NAT | Network Address Translation | 網路位址轉換；改寫封包 IP 等資訊。 | 私有 VM 經 NAT 連外。 |
| VPC | Virtual Private Cloud | 虛擬私有雲網路；隔離雲端資源的邏輯網路。 | AWS VPC 是 regional，GCP VPC 是 global。 |
| LB | Load Balancer | 負載平衡器；將流量分配至後端。 | LB 本身也需要高可用。 |
| AZ | Availability Zone | 可用區；區域內的故障域，隔離方式依平台。 | 兩台 VM 分散至不同 AZ。 |
| AWS | Amazon Web Services | Amazon 的公有雲平台。 | EC2、EKS、S3。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| VPN | Virtual Private Network | 虛擬私人網路；透過邏輯通道連接網路或用戶。 | Site-to-Site IPsec VPN 連接 IDC。 |
| GCP | Google Cloud Platform | Google 的雲端服務平台。 | Compute Engine、GKE、Cloud Interconnect。 |
| Region | Region | 雲端地理區域；服務可用性與費用依區域。 | 選接近客戶且符合資料要求的區域。 |
| CIDR | Classless Inter-Domain Routing | 無類別網域間路由；使用前綴長度表示 IP 網段。 | /24 包含 256 個 IPv4 位址，實際可用數另計。 |
| IAM | Identity and Access Management | 身分與存取管理；控制誰能對哪些資源做哪些操作。 | 限制 CI 帳號權限。 |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| VNet | Virtual Network | Azure 的虛擬網路。 | Azure hub/spoke 架構的網路容器。 |
| RPS | Requests per Second | 每秒請求數。 | 容量規劃需搭配延遲與錯誤率。 |
| RTO | Recovery Time Objective | 復原時間目標；服務允許中斷多久。 | 例如希望 15 分鐘內恢復，並非實測結果。 |
| IPAM | IP Address Management | IP 位址管理；規劃、分配並防止網段重疊。 | IDC 與六雲分配不同 CIDR。 |
| SG | Security Group | 安全群組；雲端資源的流量規則，常為有狀態。 | 只允許 LB 到 App 的 8080。 |
| EIP | Elastic IP | 彈性公網 IP，具體綁定與費用依平台。 | 公網入口或 NAT 使用。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| RDS | Relational Database Service | AWS 託管關聯式資料庫。 | PostgreSQL、MySQL 等。 |
| RPO | Recovery Point Objective | 復原點目標；可接受回復點與故障時間的差距。 | 5 分鐘 RPO 代表可接受至多約 5 分鐘的資料遺失窗口。 |
| NSG | Network Security Group | Azure 網路安全群組；依規則控制流量。 | NIC/subnet 的允許及拒絕規則。 |
| ACL | Access Control List | 存取控制清單；定義哪些來源或身份可執行特定操作。 | 防火牆規則或 Redis ACL。 |
| EKS | Elastic Kubernetes Service | AWS 託管 Kubernetes。 | 控制平面由 AWS 管理。 |
| SaaS | Software as a Service | 軟體即服務；直接使用託管應用。 | 依服務管理帳號與資料。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| FinOps | Cloud Financial Operations | 雲端財務營運方法；結合工程、財務與業務管理成本。 | 按 owner 分攤並比較單位成本。 |
| Egress | Egress | 出站流量；資料離開網路、區域或服務。 | 跨雲複寫可能增加傳輸費。 |
| HTTP | Hypertext Transfer Protocol | 應用層請求與回應協定。 | 502、503、504 需追查產生層級。 |
| EC2 | Elastic Compute Cloud | AWS 虛擬機服務。 | 建立 Linux 或 Windows VM。 |
| CLB | Cloud Load Balancer / Classic Load Balancer | 騰訊雲 CLB 為 Cloud Load Balancer；其他平台也有 Classic Load Balancer。 | 辨別產品。 |
| CCE | Cloud Container Engine | 華為雲容器引擎。 | 託管 Kubernetes。 |
| Direct Connect | Direct Connect | AWS、騰訊雲及華為雲等使用的專線產品名稱，各自架構不同。 | 依平台選擇接入元件。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| Runbook | Runbook | 操作手冊；記載症狀、步驟、驗收與回復方法。 | 值班人員依手冊處理告警。 |
| RAM | Random Access Memory | 隨機存取記憶體；執行中的程式與資料暫存。 | 不足時可能觸發 OOM。 |
| Snapshot | Snapshot | 快照；保存某時間點的資料或資源狀態。 | 與來源同故障域的快照不一定是獨立備份。 |
| PoC | Proof of Concept | 概念驗證；用小規模測試確認技術可行性。 | 在採購專線前先驗證需求。 |
| Multi-cloud | Multi-cloud | 多雲；使用多個雲端供應商。 | 不一定每個應用都跨雲部署。 |
| IaaS | Infrastructure as a Service | 基礎架構即服務；提供 VM、儲存等基礎資源。 | 仍需管理 OS 與應用。 |
| PaaS | Platform as a Service | 平台即服務；供應商管理部分平台層。 | 託管資料庫仍需管理資料與權限。 |
| VLAN | Virtual Local Area Network | 虛擬區域網路；二層邏輯分隔。 | 同一交換器劃分管理與應用網。 |
| SNAT | Source Network Address Translation | 來源位址轉換；改寫封包的來源 IP。 | Pod 出口可能以 node IP 顯示。 |
| MTU | Maximum Transmission Unit | 最大傳輸單元；鏈路可承載的最大封包大小（依層級）。 | VPN 封裝可能使有效 IP MTU 降低。 |
| CAM | Cloud Access Management | 騰訊雲存取管理。 | 角色、策略與臨時憑證。 |
| Ingress | Ingress | 入站流量；在 Kubernetes 也指 HTTP 路由資源。 | 依本文語境辨別一般入口或 K8s Ingress。 |
| ELB | Elastic Load Balancing | AWS 負載平衡服務家族。 | 包含 ALB、NLB 等。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> 從零理解雲端，能獨立選型、規劃網路、讀懂架構、盤點資源、估算成本，並設計可維護的多雲環境。

本篇由入門概念一路走到架構決策、實作及故障排查。適合剛接觸 Infra、DevOps、OPS、SRE 的新人，也可供工程師設計與審查架構時參考。文中企業案例、價格、容量與 IP 均為教學假設，並非任何真實公司的內部設計。

**先備知識：** [TCP/IP 與網路基礎](../23-network-ops/network-fundamentals.md)、[Linux](../01-foundations/linux-diagnostics.md)、[Terraform](../16-gitops-iac/terraform.md)。不熟悉也可先閱讀本篇第 1～4 節。

## 1. 什麼是雲端？與傳統機房有什麼不同？

假設公司要上線一個訂單網站。傳統機房通常要先採購硬體、上架、配置交換器、建立 VM、部署資料庫及維運。公有雲讓工程師透過 API/Console 申請這些能力，但不會自動替公司解決容量、資安、資料一致性或事故應變。

| 層級 | 地端常見做法 | 雲端做法 | 工程師仍需負責 |
|---|---|---|---|
| 運算 | 實體主機、ESXi、Proxmox | VM、容器、Serverless | OS/應用、容量、權限（依服務類型） |
| 網路 | Switch、VLAN、Router | VPC、Subnet、Route、Firewall | CIDR、連通性、安全規則 |
| 儲存 | SAN、NAS、RAID | Block、File、Object storage | 資料用途、保留、加密與還原 |
| 高可用 | 雙機、雙機房 | Multi-AZ、Multi-region | 跨故障域設計與切換驗證 |
| 交付 | 人工上架／腳本 | API、Terraform、Pipeline | 版本、審核、測試及回復 |

### IaaS、PaaS、SaaS 怎麼分？

| 模式 | 例子 | 主要取捨 |
|---|---|---|
| IaaS | EC2、GCE、Azure VM | 控制程度高，但 OS 修補、服務部署與備份工作較多 |
| PaaS／Managed | RDS、Cloud SQL、託管 Kubernetes | 供應商承擔部分平台維護；版本、應用、資料、網路及 IAM 仍需客戶管理 |
| SaaS | 使用現成託管應用 | 最少底層操作，但自訂、資料出口與供應商依賴需評估 |

責任共享：供應商保護其管理的基礎設施；客戶負責其帳戶、資料、應用與設定。確切邊界依服務及合約不同。例如 EKS 的託管控制平面不代表 Pod、node、CNI、Secret 都不用維護。

### Region、Availability Zone、故障域

Region 是地理區域，AZ 是區域內的獨立故障域（實體隔離定義依供應商）。同區域部署兩台 VM 不一定跨 AZ；兩個容器若在同一實體主機，也不是跨故障域 HA。Multi-AZ 主要處理區域內部分故障，Multi-region 則另外處理區域故障、資料複寫、DNS 及更高成本。HA 不等於 Backup，異地備份也不等於即時備援。

## 2. 六大公有雲服務對照表

| 功能 | AWS | GCP | Azure | Alibaba Cloud | Tencent Cloud | Huawei Cloud |
|---|---|---|---|---|---|---|
| 帳戶治理 | Organizations / IAM | Organization / IAM | Entra ID / Azure RBAC | Resource Directory / RAM | CAM | IAM |
| VM | EC2 | Compute Engine | Virtual Machines | ECS | CVM | ECS |
| Kubernetes | EKS | GKE | AKS | ACK | TKE | CCE |
| 私有網路 | VPC | VPC | VNet | VPC | VPC | VPC |
| 子網 | Subnet | Subnet | Subnet | vSwitch | Subnet | Subnet |
| Block storage | EBS | Persistent Disk / Hyperdisk | Managed Disks | Elastic Block Storage | CBS | EVS |
| Object storage | S3 | Cloud Storage | Blob Storage | OSS | COS | OBS |
| 負載平衡 | ELB（ALB/NLB） | Cloud Load Balancing | Load Balancer / Application Gateway | SLB（ALB/NLB/CLB） | CLB | ELB |
| 出口 NAT | NAT Gateway | Cloud NAT | NAT Gateway | NAT Gateway | NAT Gateway | NAT Gateway |
| 託管 SQL | RDS / Aurora | Cloud SQL / AlloyDB | Azure Database for PostgreSQL/MySQL、Azure SQL | ApsaraDB RDS | TencentDB | RDS |
| DNS | Route 53 | Cloud DNS | Azure DNS | Alibaba Cloud DNS | DNSPod | DNS |
| 容器 Registry | ECR | Artifact Registry | ACR | ACR | TCR | SWR |
| 日誌／監控 | CloudWatch | Cloud Logging / Monitoring | Azure Monitor | SLS / CloudMonitor | CLS / Cloud Monitor | LTS / Cloud Eye |
| 私網連接 | VPN / Direct Connect | Cloud VPN / Interconnect | VPN Gateway / ExpressRoute | VPN / Express Connect | VPN / Direct Connect | VPN / Direct Connect |

對照表用於建立技術地圖，不代表同列產品的功能、費率、SLA、API 或可用區相同。產品名稱、服務供應及版本會改變；建立資源前需確認區域、帳戶站點及官方支援範圍。

## 3. 如何選型：先收集需求，再選雲端

### 3.1 先問業務六個問題

1. 使用者在哪裡？服務需要低延遲或跨國分發嗎？
2. 資料是否有指定存放地、跨境或合規限制？是否允許託管服務？
3. 峰值 RPS、同時連線、儲存容量、資料傳輸量及成長率是多少？
4. 預期 SLO、RTO、RPO？哪些功能必須持續可用？
5. 團隊熟悉哪些工具、已有什麼帳戶、折扣、合約及顧問支援？
6. 預算是只計帳單，還是也含值班、人力、授權、遷移與退出成本？

先設硬性門檻（資料合規、目標地區、必要功能、預算上限）；任何不符合者不進入評分，不能靠其他高分抵銷。

### 3.2 範例：假想台灣 SaaS 團隊的評分

以下純示意，不是對三家供應商實際排名。假設團隊既有 AWS 經驗，但也考量 GCP 資料分析與 Azure 企業身分；權重合計 100%，每項 1～5 分。證據應由 PoC、服務清單、價格計算器及團隊盤點取得。

| 評估項目 | 權重 | 候選 A | 候選 B | 候選 C |
|---|---:|---:|---:|---:|
| 地區與客戶延遲 | 25% | 4 | 5 | 4 |
| 產品及技術相容 | 20% | 5 | 4 | 4 |
| 三年總持有成本 | 20% | 3 | 4 | 3 |
| 團隊熟悉程度 | 15% | 5 | 3 | 4 |
| 營運、備援及支援 | 15% | 4 | 4 | 4 |
| 遷移與退出能力 | 5% | 3 | 4 | 3 |
| 加權總分（滿分 5） | 100% | 4.10 | 4.10 | 3.75 |

計算：A = 4×0.25 + 5×0.20 + 3×0.20 + 5×0.15 + 4×0.15 + 3×0.05 = 4.10。A 與 B 平手時，應針對最高風險與成本不確定性做 PoC，不憑品牌決定。

### 3.3 六家雲的實務選型切入點

| 平台 | 可以優先驗證的情境 | 不可跳過的檢查 |
|---|---|---|
| AWS | 已有 EC2/EKS/RDS 生態、需要多種成熟託管服務 | IAM 複雜度、NAT/跨 AZ/出口費用、EKS 網路 |
| GCP | GKE、資料分析、全球流量入口 | Global VPC、區域服務、配額、資料出口 |
| Azure | Microsoft 企業 IT、Windows、Entra ID 整合 | Tenant/subscription、授權、VNet/NSG、AKS 身分 |
| 阿里雲 | 既有阿里雲系統或服務特定亞洲／中國市場 | 帳戶站點、區域產品、合規、RAM/vSwitch |
| 騰訊雲 | 既有騰訊雲、即時互動或影音等產品生態 | 產品區域、CAM、CLB 網路、媒體及出口計費 |
| 華為雲 | 既有華為雲或企業採購、區域服務需求 | IAM/project、CCE 網路儲存、區域支援與合約 |

不是「哪一個雲最好」，而是「哪一個雲能以可驗證的方式滿足需求」。

### 3.4 單雲、混合雲與多雲

- 單雲：初期團隊優先考慮；同一組 IAM、網路、帳單及技能較易管理。
- 混合雲：地端保留資料庫、實體設備或特殊授權，雲端負責彈性運算；需專線/VPN、路由、DNS 及監控。
- 多雲：因客戶、資料位置、既有資產或供應商退出策略選用；不必把每個服務同時部署六份。
- 跨雲 Active-Active：最難的是資料與業務一致性，不只是 DNS/LB。除非有明確需求與維運能力，先做可還原備份或主備方案。

## 4. 參考架構：以單一主要雲的企業網站為例

![企業網站請求路徑與多可用區設計](assets/multi-cloud-request.svg)

```mermaid
flowchart TD
  U["User"] --> E["DNS / CDN / WAF"]
  E --> L["HTTPS load balancer"]
  L --> A["App - Zone A"]
  L --> B["App - Zone B"]
  A --> D["Private DB writer"]
  B --> D
  D -->|Replication| R["DB standby"]
  D --> K["Independent backup"]
  A -.-> M["Metrics and logs"]
  B -.-> M
  D -.-> M
```

圖解：使用者經 DNS、CDN/WAF 及 LB，到私有網路中的應用。應用只連 DB writer，Standby 透過資料庫專屬複寫；備份及監控屬獨立支援流，不是 HTTP request 的下一跳。具狀態服務需要獨立的 failover、資料一致性與寫入權治理。

### 流量與權限矩陣（假想 Web + PostgreSQL）

| 來源 | 目的 | Port | 設計原則 |
|---|---|---|---|
| Internet | 公開 HTTPS LB／Edge | TCP 443 | TLS；如需 80 僅做 redirect |
| LB | App backend | TCP 8080 | 僅允許指定 LB 來源及健康檢查 |
| App | PostgreSQL writer | TCP 5432 | 私網、應用專用 DB identity |
| App | Redis（若使用） | TCP 6379 | 私網、ACL/TLS，依實際 listener |
| 管理者 | Bastion／受控管理通道 | 依工具 | SSO/MFA、稽核，不公開 SSH/RDP |
| App | 套件／外部 API | TCP 443 | 受控出口，必要時 NAT/Proxy/Endpoint |
| Collector | Monitoring / Logging | 依協定 | 受控 TLS、最小權限 |

LB 健康檢查只通過 TCP 或靜態頁，不一定證明訂單或資料庫功能正常；另設業務 Smoke Test。不要讓 Internet 直接存取 DB、Cache、Kubernetes API 或管理 UI。

## 5. 網路規劃：VPC、Subnet、CIDR、Route 與 NAT

### 5.1 先搞懂 IP

CIDR 的 /16 表示 16 個網路位元，IPv4 共 65,536 個位址；/24 共 256 個位址。實際可供 VM、Pod 使用的數量會扣除各平台保留 IP 及其他資源。不要看到 /24 就認為能放滿 256 台主機。

VPC/VNet 是隔離網路；Subnet 是其中的一段位址；Route Table 決定下一跳；Firewall/SG/NSG 決定允許哪些流量。NAT 用於位址轉換，不代表應用可直接從 Internet 連入，也不是防火牆替代品。

### 5.2 六大雲網路模型的重要差異

| 平台 | 網路範圍 | Subnet 特性 | 出口設計注意 |
|---|---|---|---|
| AWS | VPC 是 regional | Subnet 位於單一 AZ | 依 route table 指向 IGW 或 NAT；傳統 zonal NAT 可依 AZ 分散；確認實際支援模式 |
| GCP | VPC 是 global | Subnet 是 regional | Cloud NAT 配置於區域，搭配 Cloud Router；不是 AWS 型逐 subnet NAT route |
| Azure | VNet 是 regional | Subnet 可跨該 region 的 AZ | NAT Gateway 綁定 subnet，依 SKU/zone 支援選擇；NSG 與 UDR 另行控制 |
| 阿里雲 | VPC 是 regional | vSwitch 是 zone-level | 依 Internet NAT/SNAT、路由與 vSwitch 設計 |
| 騰訊雲 | VPC 是 regional | Subnet 有 AZ 屬性 | 檢查 route table、NAT、EIP、SG/ACL |
| 華為雲 | VPC 依 region/project | Subnet 欄位及 AZ 語意依 API／產品 | 檢查 route、NAT、EIP 及實際服務區域 |

來源：[AWS subnet](https://docs.aws.amazon.com/vpc/latest/userguide/configure-subnets.html)、[GCP VPC](https://docs.cloud.google.com/vpc/docs/vpc)、[Azure VNet](https://learn.microsoft.com/en-us/azure/reliability/reliability-virtual-network)、[Alibaba VPC](https://www.alibabacloud.com/help/en/vpc/vpc-and-vswitch)、[Tencent subnet](https://www-sg.tencentcloud.com/document/product/215/40075)、[Huawei VPC API](https://support.huaweicloud.com/intl/en-us/api-vpc/vpc_subnet01_0003.html)。

### 5.3 假想公司 IPAM 位址分配

| 環境／平台 | 預留網段 |
|---|---|
| AWS | 10.10.0.0/16 |
| GCP | 10.20.0.0/16 |
| Azure | 10.30.0.0/16 |
| 阿里雲 | 10.40.0.0/16 |
| 騰訊雲 | 10.50.0.0/16 |
| 華為雲 | 10.60.0.0/16 |
| 地端 IDC | 10.90.0.0/16 |

以 AWS 假想主區域細分：

| 用途 | AZ A | AZ B |
|---|---|---|
| 公開入口 | 10.10.0.0/24 | 10.10.1.0/24 |
| 私有應用 | 10.10.10.0/24 | 10.10.11.0/24 |
| 私有資料庫 | 10.10.20.0/24 | 10.10.21.0/24 |

其他區域及環境另行配置，不重複使用相同位址。上表是 AWS 式跨 AZ subnet 示範；GCP/Azure 的 subnet 不應為了照抄表格而硬拆成 zonal subnet。Pod CIDR、Service CIDR、VPN 對端、其他公司網段也需納入 IPAM；預留 /16 不意味著實際所有資源可直接使用。

### 5.4 AWS 式路由範例（IPv4）

| Subnet | 目的網段 | 下一跳 |
|---|---|---|
| Public A/B | 10.10.0.0/16 | local |
| Public A/B | 0.0.0.0/0 | Internet Gateway |
| Private App A | 0.0.0.0/0 | NAT Gateway A（傳統 zonal 模式） |
| Private App B | 0.0.0.0/0 | NAT Gateway B（傳統 zonal 模式） |
| DB A/B | 10.10.0.0/16 | local |
| DB A/B | Internet default route | 不配置，依需要另設私有服務入口 |

route 存在不代表 firewall 允許流量；public subnet 也不意味所有 VM 都有 public IP。私網連外可能還要 DNS、NAT、ACL、SG 與回程路由正常。跨雲互通優先使用核准 VPN／專線，確認 BGP/靜態路由、CIDR overlap、MTU、DNS split-horizon 與回程，避免非必要跨區跨雲同步。

## 6. Kubernetes 跨雲共用標準

| 可跨雲共用 | 應保留供應商差異 |
|---|---|
| Deployment、Service、ConfigMap、RBAC 基本模型 | CNI/IP 模式、Pod identity、LB controller |
| Helm、Kustomize、GitOps、Image digest | StorageClass、CSI、snapshot、Ingress annotation |
| Prometheus、OpenTelemetry、告警及 Runbook | 託管日誌、IAM、KMS、Private Endpoint |
| Release 流程與驗收規範 | node pool、autoscaling、quota、upgrade channel |

不要使用一份帶 AWS annotation 的 YAML 直接部署到所有叢集。應維護共用 base 與各雲 overlay；stateful 資料另行遷移、備份及驗證。K8s 不會消除跨雲網路、資料搬遷和成本差異。

## 7. 多雲治理與 IaC 架構

![跨雲身分、Git 審核及 IaC 管理](assets/multi-cloud-governance.svg)

```mermaid
flowchart LR
  G["Git / Review"] --> P["Plan / Policy check"]
  P --> A["Approved pipeline"]
  A --> W["AWS identity + state"]
  A --> X["GCP identity + state"]
  A --> Y["Azure identity + state"]
  A --> Z["Other cloud identities + states"]
  W --> V["Verify / Audit"]
  X --> V
  Y --> V
  Z --> V
```

共用規範，不共用高權限憑證或單一 giant Terraform state。每個 cloud/account/environment 採獨立 backend、鎖定、加密、權限與 plan 核准。以下目錄只是建議：

```text
infra/
  modules/
    aws-network/
    gcp-network/
    azure-network/
  environments/
    aws/stage/
    aws/prod/
    gcp/stage/
    azure/prod/
  policies/
  runbooks/
  .gitlab-ci.yml
```

標籤統一使用 environment、service、owner、cost-center 等；各雲支援的 tag/key 限制不同。資源名稱可用 service-env-region-purpose，明確記錄誰負責、資料分類、備份政策及費用中心。

CI/CD 流程：fmt/validate → plan → policy check → review/approval → apply（核准身份）→ smoke test → asset inventory/audit。Plan/state 可能含敏感資訊，不公開；GitOps 與 Terraform 不應同時控制同一資源。

## 8. 實作 A：不用雲端帳號的 IPAM Lab

目的：在任何資源建立前，先驗證網段分配與重疊。只使用本機 Terraform 內建函式，無第三方 provider、無雲端 API、無實際雲資源。需要 Terraform >= 1.4 及 Python 3；若工具未安裝，依官方安裝流程準備。

下載 [main.tf](https://github.com/viruskingkk/infra-gitbook/blob/main/20-cloud/labs/ipam/main.tf) 與 [validate_ipam.py](https://github.com/viruskingkk/infra-gitbook/blob/main/20-cloud/labs/ipam/validate_ipam.py) 到一個空白測試目錄。

### main.tf

```hcl
terraform {
  required_version = ">= 1.4"
}

locals {
  # 假想位址，實際使用前需由企業 IPAM 核准。
  cloud_cidrs = {
    aws     = "10.10.0.0/16"
    gcp     = "10.20.0.0/16"
    azure   = "10.30.0.0/16"
    alibaba = "10.40.0.0/16"
    tencent = "10.50.0.0/16"
    huawei  = "10.60.0.0/16"
  }
  subnet_numbers = {
    ingress_a = 0
    ingress_b = 1
    app_a     = 10
    app_b     = 11
    data_a    = 20
    data_b    = 21
  }
  network_plan = {
    for cloud, cidr in local.cloud_cidrs : cloud => {
      parent = cidr
      subnets = {
        for name, number in local.subnet_numbers :
        name => cidrsubnet(cidr, 8, number)
      }
    }
  }
}

output "network_plan" {
  value = local.network_plan
}
```

### 執行

```bash
terraform init -backend=false
terraform fmt -check
terraform validate
terraform plan
python3 validate_ipam.py
```

只做 plan，不需要 apply。Terraform 預期列出 output 變更，AWS ingress_a=10.10.0.0/24、app_a=10.10.10.0/24 等；Python 預期顯示各網段及 PASS。若把 GCP parent 改為 10.10.0.0/16 並同步修改 Python 規劃，Python 應拒絕重疊。這是兩個獨立的教學範例，實際企業 IPAM 應由單一資料來源生成並涵蓋全部實際 route/domain。

**實際驗證紀錄（2026-12-02）：** Python 範例以與 GitHub 原始檔相同的 Git blob SHA（fd1018a8b3875029d995b7b65181a1e32b43c1f5）在隔離環境執行：正常配置回傳 PASS；將 GCP 改為 AWS 相同網段的負向測試回傳 FAIL: aws overlaps gcp，exit code 1。Terraform CLI 未安裝，因此未實際執行 init/validate/plan；其輸出仍為預期結果。沒有建立任何雲端資源。

## 9. 實作 B：六大雲既有資源唯讀盤點

先安裝各家官方 CLI 或使用 Console/API Explorer。使用經授權的 sandbox 與唯讀身份，不用 root、長期共享 Access Key 或正式環境管理員。所有查詢均需相應 API 權限，預設 region/project 需先核對。以下不建立、刪除、修改雲端資源；清冊可能有敏感 ID，僅在內部保存。

### AWS

```bash
aws sts get-caller-identity
aws configure list
aws ec2 describe-vpcs --region ap-southeast-1 --query 'Vpcs[].{Id:VpcId,CIDR:CidrBlock}'
aws ec2 describe-subnets --region ap-southeast-1 --query 'Subnets[].{Id:SubnetId,AZ:AvailabilityZone,CIDR:CidrBlock}'
aws ec2 describe-route-tables --region ap-southeast-1
aws eks list-clusters --region ap-southeast-1
```

### GCP

```bash
gcloud auth list
gcloud config get-value project
gcloud compute networks list
gcloud compute networks subnets list
gcloud compute routes list
gcloud container clusters list
```

### Azure

```bash
az account show -o table
az group list -o table
az network vnet list -o table
az network nsg list -o table
az aks list -o table
```

### Alibaba Cloud

使用官方 CLI 的已核准 RAM profile，以下 cn-hangzhou 是區域範例，非要求將資源放在該區域。

```bash
aliyun version
aliyun vpc DescribeVpcs --RegionId cn-hangzhou --region cn-hangzhou
aliyun vpc DescribeVSwitches --RegionId cn-hangzhou --region cn-hangzhou
# 以 Console 核對 ACK、SLB、NAT、路由及安全組
```

### Tencent Cloud

```bash
tccli --version
tccli vpc DescribeVpcs --region ap-guangzhou
tccli vpc DescribeSubnets --region ap-guangzhou
tccli cvm DescribeInstances --region ap-guangzhou
```

### Huawei Cloud

進入已核准 project 的 Console → Virtual Private Cloud → VPC/Subnets，查看 route、CIDR、EIP、security group，再至 CCE 查看 cluster/node pool。若使用 API Explorer，選 VPC V1/V2 的 Querying Subnets，依畫面產生區域 endpoint 與簽署請求，不自行硬編 AK/SK。

```http
GET /v1/{project_id}/subnets
```

以上 URI 是官方 VPC V1/V2 查詢的路徑示意，需要正確 endpoint、project、認證及 API 版本，不可當成匿名 curl 指令。新版 V3 virtual subnet API 語意可能不同。

### 清冊交付格式

| 欄位 | 範例（虛構） |
|---|---|
| cloud / account / region | aws / lab-account / ap-southeast-1 |
| network / CIDR | demo-vpc / 10.10.0.0/16 |
| subnet / AZ | app-a / zone-a |
| default route | approved NAT |
| owner / env | infra / stage |
| backup / monitoring | policy-id / dashboard-id |
| exposed service | 443 at LB only |

空清冊可能是正確環境沒有資源，也可能是選錯 region 或無權限；不能直接判定部署失敗。清冊需核對 Console、API 與帳單。

## 10. 實作 C：從需求到第一個雲端 Web 服務（實際建置流程）

以 AWS sandbox 為例，其他雲使用第 2 節對照及各自官方操作。以下為有可能產生費用的操作流程；必須在已獲准帳戶、預算及變更範圍內進行，不使用預設 VPC 或未經審查的生產資源。

| 步驟 | 要做的事 | 驗收 |
|---|---|---|
| 1. 建立網路 | VPC、跨 AZ subnet、route、必要出口 | CIDR 正確；私有 app subnet 不直接接受 Internet 流量 |
| 2. 建立運算 | 以受支援 Linux image/VM 或既有 Lab K8s | VM/Pod 在指定網段，具健康與管理通道 |
| 3. Web 服務 | 部署測試 Nginx 或自建健康頁；先內網驗證 | HTTP 回應及日誌正常 |
| 4. LB | 建立 HTTPS listener、target group、健康檢查 | target healthy，只有 LB 對外 |
| 5. 安全 | SG、TLS、最小權限、私有 DB、日誌 | 未授權連線拒絕、核准流量通過 |
| 6. 觀測 | CPU、Memory、5xx、P95、告警、預算 | 測試事件及告警可見 |
| 7. 復原／清理 | 驗證故障切換、移除 Lab 資源 | 無殘留計費資源；保留必要證據 |

測試 VM 若需安裝套件，依 OS 套件管理器與核准出口配置。例如 Ubuntu sandbox 可執行：

```bash
sudo apt-get update
sudo apt-get install -y nginx
sudo systemctl enable --now nginx
curl -I http://127.0.0.1/
ss -lnt
```

將 LB health check 設為實際健康路徑；Web 本機正常但 LB 不健康時，不要先開放 0.0.0.0/0 到 backend。應檢查 target port、security group、health path、route 與應用 listen address。測試完按依賴順序清除 LB、VM、非必要 NAT/EIP、disk/snapshot 等可刪 Lab 資源，並核對帳單；不要刪除其他專案共用的 VPC 或資料。

## 11. 容量、HA 與 DR：用數字做決策

假設一個交易 API：

| 指標 | 假設值 |
|---|---:|
| 平日峰值 | 500 RPS |
| 活動峰值 | 1,600 RPS |
| 單台壓測可承載 | 200 RPS（已符合延遲目標） |
| 營運安全係數 | 80% |
| 設計目標 | 單 AZ 故障仍可承擔活動峰值 |

單台有效設計容量 200×0.8=160 RPS。正常至少需 10 台。若兩 AZ 平均分布且一區故障後仍需承載 1,600 RPS，另一區至少要有 10 台，因此在不依賴即時擴容的假設下需總共 20 台。若允許短時間降級或提前擴容，可採不同策略，但必須驗證啟動時間、配額、故障後容量、LB、DB、MQ 與 Cache 的共同上限。

RTO/RPO 應按業務分級，例如網站讀取 RTO 15 分鐘、交易資料 RPO 5 分鐘只是需求示例，不是所有公司通用目標。跨區備份應以實際還原與業務查詢驗證，複寫延遲也需量測。

| 方案 | 主要特徵 | 代價 |
|---|---|---|
| Multi-AZ | 同區域多故障域；通常延遲較低 | 區域級災害仍可能中斷 |
| Backup & Restore | 異地保存資料，故障後還原 | RTO 較長，需驗證備份 |
| Warm standby | 備援區保留部分運行資源 | 有常態資源、複寫及切換成本 |
| Active-Active | 多地同時承載流量 | 資料一致性、衝突、故障與營運複雜度最高 |

## 12. FinOps：不要只算 VM 價格

月度成本 = 運算 + Storage + LB/NAT + 網路資料傳輸 + DB/MQ + Monitoring/Logging + Backup + License/Support + 人力。實際帳單可能還有稅、匯率、請求量、容量級距及承諾折扣。

假設性試算（USD，不是任何供應商現行報價）：

| 成本項目 | 假設金額／月 |
|---|---:|
| VM／容器運算 | 400 |
| DB 與 Cache | 250 |
| Storage／Backup | 120 |
| LB／NAT／Network egress | 180 |
| Monitoring／Logging | 80 |
| Support／其他 | 70 |
| 合計（未含人力、稅） | 1,100 |

若每月成功交易 550,000 筆，示例直接雲成本約 0.002 USD/筆。若把帳單從 1,100 降為 900，下降 18.18%；但需確認同等流量、延遲、資料完整性及 HA 才能稱為有效優化。

先檢查閒置磁碟/EIP、過度保留 logs、無人使用的 Lab，再評估 rightsizing、autoscaling、儲存級距與承諾折扣。跨雲傳輸尤其可能同時產生來源 egress、目的接收服務與處理費用。預算告警不一定是硬性支出上限；設定責任人及定期盤點。

## 13. 日常維運與故障排查 Runbook

| 頻率 | 檢查 | 異常時 |
|---|---|---|
| 每日 | LB health、5xx、P95、DB/Queue、備份結果、費用異常 | 建 ticket；分級、定位、驗證 |
| 每週 | 容量、IP 使用率、配額、重複告警、配置 drift | 排定修正與 owner |
| 每月 | IAM/access review、patch、憑證、帳單與備份還原 | 核准變更、分批執行 |
| 每季（或依風險） | HA/DR 演練、RTO/RPO、供應商依賴 | 更新架構、Runbook 及成本模型 |

### 故障案例一：VM 連不上外網

1. 確認 VM 在預期 subnet、IP、DNS 及 route。
2. DNS 可解析但 TCP timeout：查 SG/NSG、ACL、NAT、egress proxy 及回程路由。
3. NAT endpoint 已建立不代表 route/association 正確；也要查配額、SNAT port/連線壓力。
4. TLS error：查時間、hostname、憑證鏈，不以 curl -k 當修復。
5. 復原後再測試 HTTP 及應用依賴。

```bash
ip -br addr
ip route
getent ahosts example.com
curl -sS -o /dev/null --connect-timeout 5 --max-time 15 \
  -w 'http=%{http_code} dns=%{time_namelookup} total=%{time_total}\n' \
  https://example.com/
```

### 故障案例二：Kubernetes Pod Ready，但 LB 502/503

先確認是 edge、LB 或 ingress 產生錯誤。逐層查 LB target health、Service/EndpointSlice、selector、targetPort、readiness、NetworkPolicy、backend log、DB 連線。不能只重啟所有 Pod。

```bash
kubectl config current-context
kubectl -n handbook-lab get pods,svc
kubectl -n handbook-lab get endpointslices
kubectl -n handbook-lab describe svc demo-web
kubectl -n handbook-lab logs deployment/demo-web --tail=50
```

指令需使用已建立的 [K8s Web Lab](../19-labs/kubernetes-web.md) 或替換成獲准目標。正式環境不得用錯 context。

### 故障案例三：跨雲連線慢、DB replication lag 上升

分別確認兩端 RTT、packet loss、VPN/專線狀態、MTU、路由、DB WAL/binlog 傳送及 apply 速度；對比變更、IOPS、長交易、下游消費與出口流量。網路正常不代表 DB replay 正常。先保護寫入與資料一致性，再決定降載、擴容、回切或重建；不強制跳過資料。

### 故障案例四：費用突然上升

依 billing breakdown 找出 service/region/tag，確認是流量、大量日誌、snapshot、NAT、未關閉 Lab、重試或異常資源。若疑似憑證遭濫用，交由資安流程控風險、輪替、保全與調查，而非單純刪帳單上資源。

## 14. 新人練習、驗收與進階學習

| 任務 | 可交付成果 | 通過條件 |
|---|---|---|
| 服務對照 | 六大雲功能表 | 能解釋不是 API 一對一相容 |
| 網路設計 | CIDR、Subnet、Route、流量矩陣 | 不重疊，知道誰能連 DB |
| 選型 | 權重、硬性門檻、三家 PoC 計畫 | 評分有證據、取捨清楚 |
| IPAM Lab | Terraform plan 與 Python 檢查結果 | 正常配置通過，重疊可拒絕 |
| 資源盤點 | 已核准 sandbox 清冊 | 帳戶/region/owner 正確 |
| Web Lab | LB/VM/監控與驗證紀錄 | HTTPS 正常、非授權流量拒絕 |
| HA / 成本 | 容量推導、RTO/RPO、月成本模型 | 能解釋故障後容量與資料風險 |
| 排障 | 症狀、證據、修復及驗收 | 不靠重啟碰運氣；能重現結論 |

**自我檢查：** 為什麼 GCP global VPC 不代表 subnet 也是 global？為什麼只有一個 NAT 可能是故障點？為什麼 Kubernetes Deployment replicas=3 不一定具 HA？為何跨雲 Active-Active 不只是 DNS 設定？為什麼預算告警不能當成本上限？能用自己的話回答並提供測試證據，才算理解。

## 15. 延伸閱讀與官方文件

- 六大雲個別手冊：[AWS](aws.md)、[GCP](gcp.md)、[Azure](azure.md)、[Alibaba Cloud](alibaba.md)、[Tencent Cloud](tencent.md)、[Huawei Cloud](huawei.md)。
- [FinOps 成本治理](finops.md)、[環境管理](../07-learning/environment-lifecycle.md)、[Terraform 自助式建置](../02-platform/terraform-self-service.md)、[IDC 遷移](../05-enterprise/idc-migration.md)、[備份及 DR](../04-reliability/backup-dr.md)。
- AWS：[VPC Inventory](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-inventory.html) · [Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)。
- GCP：[VPC networks](https://docs.cloud.google.com/vpc/docs/vpc) · [Cloud NAT](https://docs.cloud.google.com/nat/docs/overview) · [gcloud subnet list](https://docs.cloud.google.com/sdk/gcloud/reference/compute/networks/subnets/list)。
- Azure：[VNet / Subnets](https://learn.microsoft.com/en-us/azure/networking/design-guide/vnets-subnets) · [NAT Gateway](https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview) · [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/network/vnet)。
- Alibaba Cloud：[VPC and vSwitch](https://www.alibabacloud.com/help/en/vpc/vpc-and-vswitch) · [Network planning](https://www.alibabacloud.com/help/en/vpc/vpc-network-planning)。
- Tencent Cloud：[Subnet information](https://www-sg.tencentcloud.com/document/product/215/40075) · [DescribeVpcs](https://www-sg.tencentcloud.com/document/api/215/15778) · [TCCLI](https://www-sg.tencentcloud.com/document/product/1013/52425)。
- Huawei Cloud：[Querying Subnets](https://support.huaweicloud.com/intl/en-us/api-vpc/vpc_subnet01_0003.html) · [V3 Virtual Subnets](https://support.huaweicloud.com/intl/en-us/api-vpc/ListVirsubnets.html)。
- Terraform：[cidrsubnet 函式](https://developer.hashicorp.com/terraform/language/functions/cidrsubnet)。

**結語：** 多雲能力不等於操作六套 Console，而是能將業務需求轉成可驗證的網路、身分、交付、可靠性與成本設計，知道何時共用標準、何時尊重供應商差異。

## 16. 混合雲與地端專線：完整實戰篇

混合雲不只是 VPN 連線，還包括電信商專線、機房 cross-connect、CE/PE、VLAN、BGP、私有 DNS、雙向路由及應用驗收。正式環境優先評估雙獨立專線與獨立 VPN 備援，是否採用須依業務 SLA、成本及區域支援決定。

![混合雲雙專線與 VPN 備援](assets/hybrid-network.svg)

[深入閱讀：混合雲內網、地端拉專線、BGP 與雙線備援](hybrid-network.md)。
