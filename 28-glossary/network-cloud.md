# 網路、六大公有雲與混合雲專線｜名詞解說

每項保留英文常用名稱，提供中文白話解釋與實務例子。縮寫可能在不同產品有不同意思，請按文章語境閱讀。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 實際例子或注意事項 |
| --- | --- | --- | --- |
| Hybrid Cloud | Hybrid Cloud | 混合雲；將地端與公有雲整合運作。 | 雲端 App 透過專線存取 IDC DB。 |
| Multi-cloud | Multi-cloud | 多雲；使用多個雲端供應商。 | 不一定每個應用都跨雲部署。 |
| IaaS | Infrastructure as a Service | 基礎架構即服務；提供 VM、儲存等基礎資源。 | 仍需管理 OS 與應用。 |
| PaaS | Platform as a Service | 平台即服務；供應商管理部分平台層。 | 託管資料庫仍需管理資料與權限。 |
| SaaS | Software as a Service | 軟體即服務；直接使用託管應用。 | 依服務管理帳號與資料。 |
| Region | Region | 雲端地理區域；服務可用性與費用依區域。 | 選接近客戶且符合資料要求的區域。 |
| AZ | Availability Zone | 可用區；區域內的故障域，隔離方式依平台。 | 兩台 VM 分散至不同 AZ。 |
| VPC | Virtual Private Cloud | 虛擬私有雲網路；隔離雲端資源的邏輯網路。 | AWS VPC 是 regional，GCP VPC 是 global。 |
| VNet | Virtual Network | Azure 的虛擬網路。 | Azure hub/spoke 架構的網路容器。 |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| CIDR | Classless Inter-Domain Routing | 無類別網域間路由；使用前綴長度表示 IP 網段。 | /24 包含 256 個 IPv4 位址，實際可用數另計。 |
| IPAM | IP Address Management | IP 位址管理；規劃、分配並防止網段重疊。 | IDC 與六雲分配不同 CIDR。 |
| LAN | Local Area Network | 區域網路；有限範圍內的連接。 | 機房內網。 |
| WAN | Wide Area Network | 廣域網路；連接不同地理位置的網路。 | 跨機房或跨雲專線。 |
| VLAN | Virtual Local Area Network | 虛擬區域網路；二層邏輯分隔。 | 同一交換器劃分管理與應用網。 |
| L2 | Layer 2 / Data Link Layer | 資料鏈結層；在本地鏈路以 MAC 等資訊傳輸。 | Ethernet、VLAN、交換器。 |
| L3 | Layer 3 / Network Layer | 網路層；以 IP 與路由跨網段傳輸。 | Router、IP route。 |
| L4 | Layer 4 / Transport Layer | 傳輸層；TCP/UDP 提供端點間傳輸。 | NLB 依連線資訊轉送。 |
| L7 | Layer 7 / Application Layer | 應用層；理解應用協定與內容。 | ALB 依 HTTP host/path 路由。 |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| UDP | User Datagram Protocol | 無連線的資料報協定，不保證傳遞或順序。 | 常見 DNS 查詢。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| Private DNS | Private DNS | 私有 DNS；只在授權內網解析內部名稱。 | 雲端解析 IDC DB 名稱。 |
| Resolver | DNS resolver | 解析器；替用戶端處理 DNS 查詢。 | 轉送指定網域至企業 DNS。 |
| CNAME | Canonical Name | DNS 別名紀錄；指向另一個名稱。 | www 指向 LB 的 DNS 名稱。 |
| TTL | Time to Live | 存活時間；DNS 是快取期限，Redis 是 key 到期時間，IP 封包則是跳數限制。 | 調低 DNS TTL 不保證所有客戶立即更新。 |
| NAT | Network Address Translation | 網路位址轉換；改寫封包 IP 等資訊。 | 私有 VM 經 NAT 連外。 |
| SNAT | Source Network Address Translation | 來源位址轉換；改寫封包的來源 IP。 | Pod 出口可能以 node IP 顯示。 |
| IGW | Internet Gateway | AWS VPC 的 Internet 閘道。 | 公開 subnet 的 route 指向 IGW。 |
| SG | Security Group | 安全群組；雲端資源的流量規則，常為有狀態。 | 只允許 LB 到 App 的 8080。 |
| NSG | Network Security Group | Azure 網路安全群組；依規則控制流量。 | NIC/subnet 的允許及拒絕規則。 |
| NACL | Network Access Control List | 網路存取控制清單；AWS NACL 為無狀態 subnet 規則。 | 須同時核對請求及回程。 |
| ACL | Access Control List | 存取控制清單；定義哪些來源或身份可執行特定操作。 | 防火牆規則或 Redis ACL。 |
| UDR | User-Defined Route | Azure 使用者定義路由。 | 指定流量經 NVA。 |
| NVA | Network Virtual Appliance | 虛擬網路設備。 | 在 Azure 部署虛擬防火牆。 |
| EIP | Elastic IP | 彈性公網 IP，具體綁定與費用依平台。 | 公網入口或 NAT 使用。 |
| VPN | Virtual Private Network | 虛擬私人網路；透過邏輯通道連接網路或用戶。 | Site-to-Site IPsec VPN 連接 IDC。 |
| S2S | Site-to-Site | 站點對站點；連接兩個網路而非單一使用者。 | S2S VPN 連接企業與雲端。 |
| IPsec | Internet Protocol Security | IP 層安全協定組；可提供驗證、完整性及加密。 | 公網上的加密 VPN。 |
| MACsec | Media Access Control Security | IEEE 802.1AE 二層鏈路安全機制。 | 在支援的專線鏈路加密，非端到端保證。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| ASN | Autonomous System Number | 自治系統編號；BGP 用來辨識路由管理域。 | Lab 用 65010，正式依配發及政策。 |
| Prefix | Network prefix | 網路前綴；表示一段可路由的 IP 範圍。 | 10.10.0.0/16。 |
| AS_PATH | Autonomous System Path | BGP 路由經過的 AS 序列。 | 避免 AS 迴圈及影響選路。 |
| Local Preference | Local Preference | BGP 屬性；通常影響本 AS 對相同前綴的出口選擇。 | 高值偏好主線；不控制遠端回程。 |
| MED | Multi-Exit Discriminator | BGP 屬性；向鄰居建議入口偏好，實際採用依政策。 | 多電路時不能假設對端一定採用。 |
| ECMP | Equal-Cost Multi-Path | 等成本多路徑；在符合條件的多條路由間分流。 | 雙線並行需留意防火牆狀態。 |
| RIB | Routing Information Base | 路由資訊庫；儲存路由資訊及選路結果，依設備實作。 | BGP 學到的 route 不一定進入轉送表。 |
| FIB | Forwarding Information Base | 轉送資訊庫；設備實際用來轉送封包的表。 | BGP up 但不通時需核對 FIB。 |
| CE | Customer Edge | 企業端邊界路由設備。 | IDC 的專線交接路由器。 |
| PE | Provider Edge | 電信商／服務商邊界設備。 | 與企業 CE 或接入網互連。 |
| POP | Point of Presence | 服務接入據點。 | 電信商或雲端的專線接入機房。 |
| ODF | Optical Distribution Frame | 光纖配線架；整理及交接光纖。 | 機房 cross-connect 端點。 |
| SFP | Small Form-factor Pluggable | 小型可插拔收發模組。 | 光纖或銅線介面需核對相容性。 |
| Cross-connect | Cross-connect | 機房內實體跨接線路。 | 連接企業機櫃與電信商交接點。 |
| LOA/CFA | Letter of Authorization / Connecting Facility Assignment | 授權與接線設施分配文件，依供應商流程使用。 | 指定機房跨接資訊。 |
| MPLS | Multiprotocol Label Switching | 多協定標籤交換；服務商可用其承載 VPN 等服務。 | 企業 MPLS L3VPN。 |
| MTU | Maximum Transmission Unit | 最大傳輸單元；鏈路可承載的最大封包大小（依層級）。 | VPN 封裝可能使有效 IP MTU 降低。 |
| MSS | Maximum Segment Size | TCP 最大區段大小；限制單一 TCP segment 的資料量。 | MTU 問題時檢查 MSS。 |
| PMTUD | Path MTU Discovery | 路徑 MTU 探測。 | 小封包可通、大封包失敗時排查。 |
| RTT | Round-Trip Time | 往返時間；封包往返目的端的延遲。 | 評估跨雲 DB 同步。 |
| CRC | Cyclic Redundancy Check | 循環冗餘檢查；鏈路錯誤計數可反映封包損壞。 | 光纖/SFP 異常可能伴隨 CRC error。 |
| QoS | Quality of Service | 服務品質；依流量分類及排程控制資源使用。 | 備援頻寬不足時優先保障關鍵交易。 |
| DX | Direct Connect | AWS 的專線接入服務簡稱。 | IDC 經 VIF 接到 AWS 私網。 |
| VIF | Virtual Interface | 虛擬介面；AWS Direct Connect 或其他平台的邏輯連線元件。 | Private VIF 與 Transit VIF 用途不同。 |
| VGW | Virtual Private Gateway | AWS VPC 的虛擬私有閘道。 | 適用的 VPN 或 Direct Connect 拓撲。 |
| TGW | Transit Gateway | AWS 的網路轉送中樞。 | 集中連接多個 VPC 及地端。 |
| Cloud Router | Cloud Router | GCP 管理 BGP 動態路由的服務。 | 搭配 Interconnect VLAN attachment。 |
| VLAN attachment | VLAN attachment | GCP Interconnect 的 VLAN 邏輯連接。 | 將實體/合作夥伴連接關聯至 VPC 與 Cloud Router。 |
| ExpressRoute | Azure ExpressRoute | Azure 私有專線連接服務。 | 透過 private peering 接入 VNet。 |
| VBR | Virtual Border Router | 阿里雲虛擬邊界路由器。 | Express Connect 專線接入。 |
| CEN | Cloud Enterprise Network | 阿里雲雲企業網。 | 透過 Transit Router 連接 VPC 與 VBR。 |
| CCN | Cloud Connect Network | 騰訊雲雲聯網。 | 管理多 VPC 與支援的地端連接。 |
| Enterprise Router | Enterprise Router | 華為雲企業路由器。 | 在支援拓撲集中 VPC 與專線路由。 |
| IAM | Identity and Access Management | 身分與存取管理；控制誰能對哪些資源做哪些操作。 | 限制 CI 帳號權限。 |
| RAM role | Resource Access Management role | 阿里雲資源存取管理角色。 | 以角色或 STS 取得受控權限；不同於主機 RAM。 |
| CAM | Cloud Access Management | 騰訊雲存取管理。 | 角色、策略與臨時憑證。 |
| STS | Security Token Service | 安全權杖服務；提供暫時憑證（依平台）。 | 避免長期 Access Key。 |
| FinOps | Cloud Financial Operations | 雲端財務營運方法；結合工程、財務與業務管理成本。 | 按 owner 分攤並比較單位成本。 |
| Egress | Egress | 出站流量；資料離開網路、區域或服務。 | 跨雲複寫可能增加傳輸費。 |
| Ingress | Ingress | 入站流量；在 Kubernetes 也指 HTTP 路由資源。 | 依本文語境辨別一般入口或 K8s Ingress。 |
| LB | Load Balancer | 負載平衡器；將流量分配至後端。 | LB 本身也需要高可用。 |
| ELB | Elastic Load Balancing | AWS 負載平衡服務家族。 | 包含 ALB、NLB 等。 |
| ALB | Application Load Balancer | 應用層負載平衡器，AWS 產品以 HTTP/HTTPS 為主。 | 依 host/path 分流。 |
| NLB | Network Load Balancer | 網路層級的負載平衡產品，AWS NLB 主要處理 L4。 | TCP/TLS/UDP 依 listener 支援。 |
| CDN | Content Delivery Network | 內容傳遞網路；讓可快取內容靠近使用者。 | 靜態網站資源加速。 |
| WAF | Web Application Firewall | Web 應用防火牆；依 HTTP 規則或訊號防護。 | 不是所有 DDoS 或應用漏洞的替代方案。 |
| Origin | Origin server | 來源站；提供原始內容或應用回應的服務。 | 限制只能由核准 CDN/Proxy 存取。 |
| Upstream | Upstream | 上游服務；代理將請求轉送的後端。 | Nginx upstream 可能是 API。 |
| WebSocket | WebSocket | 持續雙向通訊協定，通常由 HTTP 握手升級。 | 即時互動或推送。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| HTTP | Hypertext Transfer Protocol | 應用層請求與回應協定。 | 502、503、504 需追查產生層級。 |
| TTFB | Time to First Byte | 至收到第一個回應位元組的時間；量測方式可能含多個連線階段。 | curl time_starttransfer 是累計時間。 |
| RPS | Requests per Second | 每秒請求數。 | 容量規劃需搭配延遲與錯誤率。 |
| TPS | Transactions per Second | 每秒交易數；需定義交易範圍。 | 不能直接由同時在線人數換算。 |
| AWS | Amazon Web Services | Amazon 的公有雲平台。 | EC2、EKS、S3。 |
| GCP | Google Cloud Platform | Google 的雲端服務平台。 | Compute Engine、GKE、Cloud Interconnect。 |
| EC2 | Elastic Compute Cloud | AWS 虛擬機服務。 | 建立 Linux 或 Windows VM。 |
| EKS | Elastic Kubernetes Service | AWS 託管 Kubernetes。 | 控制平面由 AWS 管理。 |
| S3 | Simple Storage Service | AWS 物件儲存。 | 備份、靜態檔案。 |
| EBS | Elastic Block Store | AWS 區塊儲存。 | EC2 磁碟。 |
| RDS | Relational Database Service | AWS 託管關聯式資料庫。 | PostgreSQL、MySQL 等。 |
| GCE | Google Compute Engine | Google Cloud 虛擬機。 | Instance group。 |
| GKE | Google Kubernetes Engine | Google Cloud 託管 Kubernetes。 | Standard 或 Autopilot。 |
| GCS | Google Cloud Storage | Google Cloud 物件儲存常用稱法。 | 儲存備份。 |
| AKS | Azure Kubernetes Service | Azure 託管 Kubernetes。 | 與 VNet 及身分服務整合。 |
| ECS | Elastic Compute Service / Elastic Cloud Server | 阿里雲與華為雲的 VM；AWS ECS 則為 Elastic Container Service。 | 依供應商辨別。 |
| ACK | Alibaba Cloud Container Service for Kubernetes | 阿里雲 Kubernetes 服務。 | 不同於 MQ 的確認訊息 ACK。 |
| OSS | Object Storage Service | 阿里雲物件儲存。 | 備份、靜態內容。 |
| SLB | Server Load Balancer | 阿里雲負載平衡服務。 | 依產品選 ALB、NLB 或 CLB。 |
| CVM | Cloud Virtual Machine | 騰訊雲虛擬機。 | 運算節點。 |
| TKE | Tencent Kubernetes Engine | 騰訊雲 Kubernetes 平台。 | 容器編排。 |
| COS | Cloud Object Storage | 騰訊雲物件儲存。 | 資料與備份。 |
| CLB | Cloud Load Balancer / Classic Load Balancer | 騰訊雲 CLB 為 Cloud Load Balancer；其他平台也有 Classic Load Balancer。 | 辨別產品。 |
| CBS | Cloud Block Storage | 騰訊雲區塊儲存。 | CVM 磁碟。 |
| CCE | Cloud Container Engine | 華為雲容器引擎。 | 託管 Kubernetes。 |
| EVS | Elastic Volume Service | 華為雲區塊儲存。 | ECS 磁碟。 |
| OBS | Object Storage Service | 華為雲物件儲存。 | 備份。 |
| ACR | Azure Container Registry / Alibaba Cloud Container Registry | Azure 與阿里雲的映像倉庫常用縮寫。 | 依平台辨別。 |
| TCR | Tencent Container Registry | 騰訊雲映像倉庫。 | 容器映像分發。 |
| SWR | SoftWare Repository for Container | 華為雲映像倉庫。 | CCE 拉取映像。 |
| Cloud Interconnect | Cloud Interconnect | Google Cloud 專線服務。 | Dedicated 或 Partner。 |
| Express Connect | Express Connect | 阿里雲專線服務。 | VBR、CEN。 |
| Direct Connect | Direct Connect | AWS、騰訊雲及華為雲等使用的專線產品名稱，各自架構不同。 | 依平台選擇接入元件。 |
| Private Endpoint | Private Endpoint | 透過私網機制存取服務的端點。 | 通常需搭配私有 DNS。 |
| FRR | FRRouting | 開源路由軟體套件。 | 隔離 Lab 模擬 BGP。 |
| Prefix filter | Prefix filter | 路由前綴過濾。 | 只收送核准網段。 |
| Route leak | Route leak | 路由意外傳播至不應接收的網路。 | 可能造成流量誤送。 |
| BGP peer | Border Gateway Protocol peer | BGP 鄰居，交換路由的對端。 | CE 與雲端 edge。 |
| Peering | Peering | 網路對等互連，具體規則依產品。 | 不一定可任意 transit。 |
| Private peering | Private peering | 專線私有網路對等連線。 | Azure ExpressRoute。 |
| Circuit | Circuit | 電路；電信商或雲端交付的專線資源。 | 核對 ID、速率、實體路徑。 |
| Last mile | Last mile | 最後一哩；服務商至客戶據點的接入段。 | 共用路徑可能同時故障。 |
| RFC1918 | Request for Comments 1918 | 定義常用 IPv4 私有網段的 RFC。 | 10/8、172.16/12、192.168/16。 |

[回到技術名詞索引](README.md)
