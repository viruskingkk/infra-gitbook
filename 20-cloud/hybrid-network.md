# 混合雲內網架構：地端 IDC、專線與六大公有雲

## 閱讀前：專業名詞與縮寫解說

英文原名、中文解釋及使用情境如下；指令與參數保留原文。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| IDC | Internet Data Center | 資料中心／機房；集中放置伺服器及網路設備的場所。 | 台灣地端機房。 |
| VPN | Virtual Private Network | 虛擬私人網路；透過邏輯通道連接網路或用戶。 | Site-to-Site IPsec VPN 連接 IDC。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| VLAN | Virtual Local Area Network | 虛擬區域網路；二層邏輯分隔。 | 同一交換器劃分管理與應用網。 |
| CE | Customer Edge | 企業端邊界路由設備。 | IDC 的專線交接路由器。 |
| ASN | Autonomous System Number | 自治系統編號；BGP 用來辨識路由管理域。 | Lab 用 65010，正式依配發及政策。 |
| Prefix | Network prefix | 網路前綴；表示一段可路由的 IP 範圍。 | 10.10.0.0/16。 |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| Direct Connect | Direct Connect | AWS、騰訊雲及華為雲等使用的專線產品名稱，各自架構不同。 | 依平台選擇接入元件。 |
| L2 | Layer 2 / Data Link Layer | 資料鏈結層；在本地鏈路以 MAC 等資訊傳輸。 | Ethernet、VLAN、交換器。 |
| Resolver | DNS resolver | 解析器；替用戶端處理 DNS 查詢。 | 轉送指定網域至企業 DNS。 |
| AWS | Amazon Web Services | Amazon 的公有雲平台。 | EC2、EKS、S3。 |
| VPC | Virtual Private Cloud | 虛擬私有雲網路；隔離雲端資源的邏輯網路。 | AWS VPC 是 regional，GCP VPC 是 global。 |
| WAN | Wide Area Network | 廣域網路；連接不同地理位置的網路。 | 跨機房或跨雲專線。 |
| MTU | Maximum Transmission Unit | 最大傳輸單元；鏈路可承載的最大封包大小（依層級）。 | VPN 封裝可能使有效 IP MTU 降低。 |
| GCP | Google Cloud Platform | Google 的雲端服務平台。 | Compute Engine、GKE、Cloud Interconnect。 |
| FRR | FRRouting | 開源路由軟體套件。 | 隔離 Lab 模擬 BGP。 |
| SLA | Service Level Agreement | 服務水準協議；與客戶約定的承諾及條件。 | 違約可能有補償，依合約。 |
| VNet | Virtual Network | Azure 的虛擬網路。 | Azure hub/spoke 架構的網路容器。 |
| L3 | Layer 3 / Network Layer | 網路層；以 IP 與路由跨網段傳輸。 | Router、IP route。 |
| SNAT | Source Network Address Translation | 來源位址轉換；改寫封包的來源 IP。 | Pod 出口可能以 node IP 顯示。 |
| Local Preference | Local Preference | BGP 屬性；通常影響本 AS 對相同前綴的出口選擇。 | 高值偏好主線；不控制遠端回程。 |
| PE | Provider Edge | 電信商／服務商邊界設備。 | 與企業 CE 或接入網互連。 |
| DX | Direct Connect | AWS 的專線接入服務簡稱。 | IDC 經 VIF 接到 AWS 私網。 |
| ExpressRoute | Azure ExpressRoute | Azure 私有專線連接服務。 | 透過 private peering 接入 VNet。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| Circuit | Circuit | 電路；電信商或雲端交付的專線資源。 | 核對 ID、速率、實體路徑。 |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| IPAM | IP Address Management | IP 位址管理；規劃、分配並防止網段重疊。 | IDC 與六雲分配不同 CIDR。 |
| LAN | Local Area Network | 區域網路；有限範圍內的連接。 | 機房內網。 |
| UDP | User Datagram Protocol | 無連線的資料報協定，不保證傳遞或順序。 | 常見 DNS 查詢。 |
| ACL | Access Control List | 存取控制清單；定義哪些來源或身份可執行特定操作。 | 防火牆規則或 Redis ACL。 |
| IPsec | Internet Protocol Security | IP 層安全協定組；可提供驗證、完整性及加密。 | 公網上的加密 VPN。 |
| SFP | Small Form-factor Pluggable | 小型可插拔收發模組。 | 光纖或銅線介面需核對相容性。 |
| LOA/CFA | Letter of Authorization / Connecting Facility Assignment | 授權與接線設施分配文件，依供應商流程使用。 | 指定機房跨接資訊。 |
| RTT | Round-Trip Time | 往返時間；封包往返目的端的延遲。 | 評估跨雲 DB 同步。 |
| VIF | Virtual Interface | 虛擬介面；AWS Direct Connect 或其他平台的邏輯連線元件。 | Private VIF 與 Transit VIF 用途不同。 |
| Cloud Router | Cloud Router | GCP 管理 BGP 動態路由的服務。 | 搭配 Interconnect VLAN attachment。 |
| CCN | Cloud Connect Network | 騰訊雲雲聯網。 | 管理多 VPC 與支援的地端連接。 |
| Enterprise Router | Enterprise Router | 華為雲企業路由器。 | 在支援拓撲集中 VPC 與專線路由。 |
| IAM | Identity and Access Management | 身分與存取管理；控制誰能對哪些資源做哪些操作。 | 限制 CI 帳號權限。 |
| Express Connect | Express Connect | 阿里雲專線服務。 | VBR、CEN。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Multi-cloud | Multi-cloud | 多雲；使用多個雲端供應商。 | 不一定每個應用都跨雲部署。 |
| CIDR | Classless Inter-Domain Routing | 無類別網域間路由；使用前綴長度表示 IP 網段。 | /24 包含 256 個 IPv4 位址，實際可用數另計。 |
| Private DNS | Private DNS | 私有 DNS；只在授權內網解析內部名稱。 | 雲端解析 IDC DB 名稱。 |
| CNAME | Canonical Name | DNS 別名紀錄；指向另一個名稱。 | www 指向 LB 的 DNS 名稱。 |
| TTL | Time to Live | 存活時間；DNS 是快取期限，Redis 是 key 到期時間，IP 封包則是跳數限制。 | 調低 DNS TTL 不保證所有客戶立即更新。 |
| SG | Security Group | 安全群組；雲端資源的流量規則，常為有狀態。 | 只允許 LB 到 App 的 8080。 |
| S2S | Site-to-Site | 站點對站點；連接兩個網路而非單一使用者。 | S2S VPN 連接企業與雲端。 |
| MACsec | Media Access Control Security | IEEE 802.1AE 二層鏈路安全機制。 | 在支援的專線鏈路加密，非端到端保證。 |
| AS_PATH | Autonomous System Path | BGP 路由經過的 AS 序列。 | 避免 AS 迴圈及影響選路。 |
| MED | Multi-Exit Discriminator | BGP 屬性；向鄰居建議入口偏好，實際採用依政策。 | 多電路時不能假設對端一定採用。 |
| ECMP | Equal-Cost Multi-Path | 等成本多路徑；在符合條件的多條路由間分流。 | 雙線並行需留意防火牆狀態。 |
| RIB | Routing Information Base | 路由資訊庫；儲存路由資訊及選路結果，依設備實作。 | BGP 學到的 route 不一定進入轉送表。 |
| POP | Point of Presence | 服務接入據點。 | 電信商或雲端的專線接入機房。 |
| ODF | Optical Distribution Frame | 光纖配線架；整理及交接光纖。 | 機房 cross-connect 端點。 |
| Cross-connect | Cross-connect | 機房內實體跨接線路。 | 連接企業機櫃與電信商交接點。 |
| MPLS | Multiprotocol Label Switching | 多協定標籤交換；服務商可用其承載 VPN 等服務。 | 企業 MPLS L3VPN。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> 學習目標：能從電信商專線申請、機房設備與 BGP，到雲端私網、DNS、資安與雙線備援，完成一份可交付、可驗收的企業混合雲設計。

本文使用虛構 IP、ASN、設備與服務，所有變更須經核准。專線、閘道、VPN、流量及交叉連接可能收費。專線不是免費服務，也不必然加密。

## 1. 什麼是混合雲內網？

假設一家企業在地端機房有 VMware/Proxmox、ERP、資料庫、AD、DNS 與備份平台，想將網站與 Kubernetes 放到雲端，但仍需從雲端應用透過私有 IP 存取地端資料庫。此時可透過電信商專線或 Site-to-Site VPN 連接地端和雲端。兩邊可以維持各自的路由網段，不需要將同一 VLAN 延伸至整個雲端。

| 方案 | 工作原理 | 適合情況 | 限制 |
|---|---|---|---|
| 公網 IPsec VPN | 在 Internet 建立加密通道 | 快速 PoC、分公司、備援 | 延遲與丟包受 Internet 影響 |
| 電信商 L2 專線／Ethernet | 提供企業到雲端接入點的二層傳輸 | 自行管理 CE 路由及 BGP | 需確認 VLAN、光纖、交接點、電路 SLA |
| 電信商 MPLS L3VPN | 電信商管理部分三層路由 | 多分公司、既有 WAN 整合 | BGP 及路由政策控制取決於合約 |
| 雲端專線服務 | 雲端接入點至 VPC/VNet 的私網連接 | 大量、穩定、可預測的企業流量 | 需要電路與雲端資源，並非直接把線插進 VPC |
| 雙專線＋VPN | 獨立電路及額外 Internet 備援 | 關鍵交易、長期混合雲 | 成本、路由及故障演練較複雜 |

專線可能由電信商提供共享承載服務或獨享實體連接，需以實際合約為準。私有路由不等於加密；敏感流量應採應用 TLS 或經驗證的 IPsec/MACsec 支援方式。

## 2. 整體企業拓撲

![雙專線及 VPN 備援拓撲](assets/hybrid-network.svg)

```mermaid
flowchart LR
  subgraph IDC["On-premises IDC"]
    DB["DB / AD / DNS"]
    SW["Core switches"]
    FW["Firewall HA"]
    A["CE router A"]
    B["CE router B"]
    DB --- SW --- FW
    FW --- A
    FW --- B
  end
  A --- L1["Carrier A / Cross-connect"]
  B --- L2["Carrier B / Cross-connect"]
  L1 --- P1["Cloud edge A"]
  L2 --- P2["Cloud edge B"]
  FW -.-> V["Independent Internet / IPsec VPN"]
  P1 --- H["Cloud routing hub"]
  P2 --- H
  V -.-> H
  H --- P["Production VPC / VNet"]
  H --- S["Shared services VPC / VNet"]
  P --- K["Private VM / Kubernetes"]
  S --- DNS["Private DNS / Resolver"]
```

CE（Customer Edge）是企業端路由器；PE（Provider Edge）是電信商端設備。Cloud edge 是供應商專線接入點。路由 hub 可以是 Transit Gateway、Cloud Router 搭配適用拓撲、Azure hub VNet/Virtual WAN 或其他雲路由產品；不同產品不是完全對等。

雙線必須核對是否真的經過不同實體管道、電信商 POP、CE/PE、雲端接入點、電源及設備。兩個 VLAN 共用同一條光纖不算兩條獨立實體專線。VPN 也要檢查是否共用相同最後一哩。

## 3. 六大公有雲專線服務對照

| 雲端 | 專線產品 | 路由接入方式 | 多網路擴展 | 備援方式 |
|---|---|---|---|---|
| AWS | Direct Connect | Private VIF + VGW/DX Gateway，或 Transit VIF + DX Gateway | Transit Gateway | 第二 DX、Site-to-Site VPN |
| GCP | Dedicated / Partner Interconnect | VLAN attachment + Cloud Router (BGP) | VPC / 適用 Network Connectivity Center 拓撲 | 第二連接、HA VPN |
| Azure | ExpressRoute | Circuit + Azure private peering + ExpressRoute Gateway | Hub VNet / Virtual WAN | 第二 circuit、S2S VPN（支援條件） |
| 阿里雲 | Express Connect | Physical Connection + VBR | CEN Transit Router | 第二專線、VPN Gateway |
| 騰訊雲 | Direct Connect | Connection + Dedicated Tunnel + Direct Connect Gateway | CCN | 第二連接、支援的 VPN/CCN 拓撲 |
| 華為雲 | Direct Connect | Connection + Virtual Interface + Virtual Gateway | Enterprise Router（依支援模式） | 第二專線、VPN |

逐家部署請看 [AWS](aws.md)、[GCP](gcp.md)、[Azure](azure.md)、[阿里雲](alibaba.md)、[騰訊雲](tencent.md)、[華為雲](huawei.md)。先確認接入城市、區域、產品規格、路由上限、SLA 及費用。

## 4. 地端拉專線：從需求到開通

| 階段 | 主要工作 | 交付證據 |
|---|---|---|
| 需求 | 確認 IDC 地址、接入城市、頻寬、峰值流量、延遲、SLA、備援及交期 | 需求單、網路拓撲 |
| 詢價 | 詢問電信商/雲端合作夥伴是否支援目標接入點、L2/L3、獨享/共享頻寬 | 報價、責任邊界、路由管理方式 |
| 訂線 | 確認 circuit/port、LOA/CFA 或 pairing key/service key 等產品要求 | 電路 ID、交接文件 |
| 施工 | 機房 cross-connect、光纖、ODF、SFP、CE/PE 交接、A/B 路徑 | 施工與光功率驗收、設備 port |
| L2 | 確認交接速率、duplex、VLAN ID、MTU、介面及錯誤計數 | Interface UP、無異常丟包 |
| L3 | 設定點對點位址、BGP ASN、路由過濾、雲端 gateway 與回程 | BGP Established、路由表 |
| 安全 | 防火牆、私網 DNS、加密、權限、監控 | 允許/拒絕測試 |
| 驗收 | 主線、備線、VPN、應用及資料一致性演練 | 驗收紀錄、回切方案、聯絡窗口 |

台灣地端實際拉線需由電信商確認服務可達性、機房進線、最後一哩、跨接費與工期；不能只憑雲端 Console 的 Connection 狀態認定已交付。LOA/CFA、pairing key、service key 等依供應商不同，不是每種連接都要同一種文件。

## 5. IPAM、VLAN、ASN 與路由設計

> **名詞備註：** IPAM（IP Address Management，IP 位址管理）負責網段分配；VLAN（Virtual Local Area Network，虛擬區域網路）區隔二層網路；ASN（Autonomous System Number，自治系統編號）辨識路由管理域；BGP（Border Gateway Protocol，邊界閘道協定）交換可達網段，不是專線本身，也不提供加密。電路 Up、BGP Established、路由可轉送、業務正常是不同驗收層級。

使用 [多雲 IPAM 手冊](multi-cloud.md) 的虛構網段。以下僅示例，不是雲端實際配發 BGP IP 或 VLAN。

| 用途 | CIDR / IP | 說明 |
|---|---|---|
| IDC 應用網 | 10.90.10.0/24 | 地端應用 |
| IDC DB | 10.90.20.0/24 | 資料庫 |
| IDC 管理 | 10.90.30.0/24 | 限制跨雲可達性 |
| AWS VPC | 10.10.0.0/16 | 雲端 |
| AWS App | 10.10.10.0/24 | 僅此網段可連地端 DB |
| GCP VPC 預留 | 10.20.0.0/16 | 另行分配，避免 overlap |
| BGP Lab link A | 192.0.2.0/30 | 文件用 IP，CE .1、peer .2 |
| BGP Lab link B | 198.51.100.0/30 | 文件用 IP，CE .1、peer .2 |
| IDC ASN / 模擬雲 ASN | 65010 / 65020 | 私有 ASN 示意，正式依各雲要求 |

BGP 透過 TCP 179 建立鄰居並交換 prefix。AS_PATH 可防止部分迴圈及影響路徑選擇；Local Preference 影響本 AS 出口，MED、AS prepend、community 的實際效果依供應商政策。路由選擇先依最長前綴（longest prefix match）決定對應目的網段，再按各系統選路規則處理同一 prefix。不可假設 local preference 可以讓 /16 永遠勝過 /24。

### 雙向路由表

| 位置 | 目的 | Next hop |
|---|---|---|
| IDC Core | 10.10.0.0/16 | Firewall/CE |
| IDC CE | 10.10.0.0/16 | 專線 A/B 的 BGP peer；VPN 備援 |
| Cloud routing hub | 10.90.20.0/24 | 專線 attachment 或 VPN |
| App subnet route | 10.90.20.0/24 | Cloud gateway/hub |
| IDC DB subnet | 10.10.10.0/24 或批准範圍 | IDC Core/Firewall |

只廣告核准 prefix，不把 0.0.0.0/0、整個 RFC1918 或其他客戶路由意外送往雲端。雙雲之間的 transit 預設禁止；需要時獨立核准，避免 route leak 與非預期費用。BGP 鄰居 Established 只代表 session 成功，不代表 route accepted、installed 或應用可達。

## 6. 地端 Router BGP 設定練習

> **名詞備註：** prefix-list 是前綴清單；route-map 是路由政策；remote-as 是鄰居 ASN；router-id 是 BGP 識別值；address-family ipv4 unicast 是 IPv4 單播路由族。RIB（Routing Information Base）是路由資訊庫；FIB（Forwarding Information Base）是實際轉送資訊庫。

使用獨立 FRRouting Lab 或 GNS3/EVE-NG 類型隔離環境。先將兩台模擬路由器接在無外網的測試 L2 網路，設定 A=192.0.2.1/30、B=192.0.2.2/30；再配置各自的測試 LAN 或 loopback，確保下列 network prefix 已存在於 RIB（FRR network import-check）。不要將這些文件 IP、ASN、設定直接套到企業設備。

### CE A（FRR 風格示例）

```text
ip prefix-list TO-CLOUD seq 10 permit 10.90.20.0/24
ip prefix-list FROM-CLOUD seq 10 permit 10.10.10.0/24
route-map EXPORT permit 10
 match ip address prefix-list TO-CLOUD
route-map IMPORT permit 10
 match ip address prefix-list FROM-CLOUD
router bgp 65010
 bgp router-id 192.0.2.1
 neighbor 192.0.2.2 remote-as 65020
 address-family ipv4 unicast
  network 10.90.20.0/24
  neighbor 192.0.2.2 activate
  neighbor 192.0.2.2 route-map IMPORT in
  neighbor 192.0.2.2 route-map EXPORT out
 exit-address-family
```

### 模擬雲端 Router B

```text
ip prefix-list TO-IDC seq 10 permit 10.10.10.0/24
ip prefix-list FROM-IDC seq 10 permit 10.90.20.0/24
route-map EXPORT permit 10
 match ip address prefix-list TO-IDC
route-map IMPORT permit 10
 match ip address prefix-list FROM-IDC
router bgp 65020
 bgp router-id 192.0.2.2
 neighbor 192.0.2.1 remote-as 65010
 address-family ipv4 unicast
  network 10.10.10.0/24
  neighbor 192.0.2.1 activate
  neighbor 192.0.2.1 route-map IMPORT in
  neighbor 192.0.2.1 route-map EXPORT out
 exit-address-family
```

route-map 未匹配的路由被拒絕。正式環境還需 neighbor authentication（若支援）、max-prefix、設備管理 ACL、實際雲端 ASN 與供應商規則。這是 BGP 配置片段，不含 OS 安裝、介面及 host forwarding 全部設定，尚未執行 FRR 實機測試。

```bash
vtysh -c 'show bgp ipv4 unicast summary'
vtysh -c 'show bgp ipv4 unicast'
vtysh -c 'show ip route bgp'
ip route get 10.10.10.10
```

預期 CE A 接收 10.10.10.0/24，模擬雲接收 10.90.20.0/24。未授權 prefix 不應被接受。實際測試時需在對端 LAN 配置可連線的測試主機，確認 return path 與 forwarding。

## 7. 私網 DNS：讓雲端與地端都能解析

> **名詞備註：** DNS（Domain Name System，網域名稱系統）負責名稱解析；Resolver 是解析器；Conditional forwarding 是依網域尾碼轉送；Split-horizon DNS 是依查詢來源提供不同解析結果。例如內網解析為私有 IP，外網使用公開入口。

假設地端內部網域為 corp.example（虛構），雲端內部服務為 cloud.corp.example。公司 DNS 與雲端 DNS Resolver 採條件轉送，而非將 private zone 發布到 Internet。

| 來源 | 查詢 suffix | 轉送目標 |
|---|---|---|
| IDC DNS | cloud.corp.example | 雲端 inbound resolver endpoint |
| 雲端 DNS | corp.example（不含更精確的雲端權威區） | IDC DNS 的核准 IP |
| App | db.corp.example | 由其所在環境 DNS 路徑解析 |

AWS Route 53 Resolver inbound/outbound endpoint、GCP Cloud DNS inbound/outbound forwarding、Azure DNS Private Resolver 等有不同配置與限制。其他雲使用支援的私網 DNS/轉送產品，必要時部署受控 DNS forwarder。Private Endpoint 常需要額外的私有 DNS zone；不能只建立 endpoint 就假設地端可解析。

```bash
# 使用自己的已核准 DNS 測試位址
dig @10.90.10.53 db.corp.example A
dig @10.90.10.53 api.cloud.corp.example A
dig +tcp @10.90.10.53 api.cloud.corp.example A
```

測試 UDP/TCP 53、兩端名稱、CNAME、TTL 與快取；避免互相轉送造成 DNS loop。Private DNS 並不等同網路權限，仍須防火牆與 IAM。

## 8. 防火牆與 Kubernetes 私網連通

| 來源 | 目的 | Port | 授權 |
|---|---|---|---|
| 雲端 App 10.10.10.0/24 | IDC DB 10.90.20.10 | TCP 5432 | 指定服務帳號、TLS |
| 雲端 Resolver | IDC DNS | UDP/TCP 53 | 僅指定 resolver |
| IDC 管理區 | 私有 API／管理服務 | TCP 443（依產品） | VPN/專線、SSO、RBAC |
| 其他工作負載 | IDC DB／管理網段 | 任意 | 預設拒絕 |

Kubernetes 的 Pod 到 IDC 流量可能使用 Pod IP 或 node SNAT IP，依 CNI、SNAT、egress gateway 配置而異。先用 IDC 防火牆 log 確認實際來源，再制定規則。Service ClusterIP 通常不是可直接跨 WAN 路由的服務入口；使用 Internal LB 或核准 Gateway。私有 K8s API endpoint 需有管理網路、DNS、雲端 IAM 及 Kubernetes RBAC。

## 9. 專線 HA 與 VPN 回切

> **名詞備註：** HA（High Availability，高可用）不是永不中斷；Failover 是故障切換，Failback 是回切；ECMP（Equal-Cost Multi-Path）是等成本多路徑；BFD（Bidirectional Forwarding Detection）是雙向轉送偵測，須雙端支援。路由收斂與業務恢復時間不同。

主線＋備線都可以設成 active/active 或 active/standby，視產品 ECMP 與防火牆狀態而定。主備策略必須在**雙方向**驗證；單側 local preference 不足以控制雙向流量。非對稱路由可能導致 stateful firewall 丟包。VPN 可選擇獨立 Internet 線路備援，但要確認吞吐、MTU、加密及 BGP 路由優先順序。

例：業務要求主線故障後 60 秒內恢復關鍵交易、備線至少承擔 600 Mbps。若平常有 800 Mbps，備線僅 200 Mbps，必須預先定義降級優先級或增加備線容量。60 秒與頻寬均為假設驗收目標，不代表供應商保證。

```mermaid
flowchart TD
  A["Approved test window"] --> B["Capture baseline routes and business probes"]
  B --> C["Isolate primary link"]
  C --> D{"Backup routes and business OK?"}
  D -->|Yes| E["Observe capacity and convergence"]
  D -->|No| R["Abort and restore known-good path"]
  E --> F["Restore primary and verify policy"]
  F --> G["Record disruption and sign-off"]
```

不要在未核准情況拔光纖、關 BGP 鄰居或重啟防火牆。先測試單一電路、再測雙線故障走 VPN、最後演練回切；若有實際資料寫入，另核對交易完整性。

## 10. 排障 Runbook：由 Layer 1 到應用

| 症狀 | 優先證據 | 處理方向 |
|---|---|---|
| 電路 Down | 光功率、CRC、interface、電信商 NOC | 分辨光纖/SFP/交接點故障 |
| VLAN 不通 | tag、封裝、native VLAN、MTU | 雙方核對 L2 |
| BGP Idle/Active | TCP 179、peer IP、ASN、認證 | 檢查鄰居、ACL 與 L3 |
| BGP Up 但無路由 | advertised/received prefix、prefix-list、gateway propagation | 只補核准路由 |
| 單向通 | return route、防火牆 session、SNAT | 釐清非對稱路由 |
| 小封包通、大封包卡 | MTU、PMTUD、MSS、VPN overhead | 檢查路徑 MTU，不隨意調 Jumbo |
| DNS 正常但 DB timeout | route、SG、IDC firewall、DB listener | 核對 TCP 5432 及實際來源 |
| 專線慢 | utilization、loss、RTT、retransmit、QoS | 區分 WAN、應用及 DB 瓶頸 |

```bash
ip route get 10.90.20.10
# 授權測試主機才執行
ping -c 4 10.90.20.10
nc -vz -w 5 10.90.20.10 5432
tracepath 10.90.20.10
# 依路徑 MTU 假設檢測 IPv4；ICMP 可能被過濾
ping -M do -s 1472 -c 3 10.90.20.10
```

不要把 ping 成功等同 DB 正常；再用最小權限 DB user 測試 SELECT 1。大量吞吐測試使用核准的 iperf3 端點、維護窗口及限速，不在正式專線上無限制跑滿頻寬。

## 11. 專線成本、頻寬與驗收

1 Gbps 是線速，並非保證應用可持續達 125 MB/s。假設每天需同步 300 GB（十進位）、窗口 2 小時，純資料平均約 333 Mbps；以 70% 可用頻寬估算需要約 477 Mbps，尚需加密、協定、重試、其他流量與峰值餘裕。實際以壓測與業務要求決定。

費用應納入電信商月租、安裝、機房跨接、設備、雲端 port/attachment/gateway、資料傳輸、VPN、監控、備援及人力。不使用虛構供應商報價。

| 驗收項 | 示例通過條件 |
|---|---|
| L1/L2 | A/B 電路、VLAN、錯誤計數正常 |
| BGP | 雙端 Established，核准路由存在、禁止路由未傳播 |
| 雙向連通 | App→IDC DB、IDC→Internal API 正常 |
| DNS | 私有域名雙向解析，公網不暴露 |
| 安全 | 非授權來源被拒，TLS 驗證成功 |
| 容量 | 依核准目標測量 RTT、丟包及吞吐 |
| Failover | 記錄收斂、業務恢復時間、回切與資料一致性 |
| 維運交接 | 拓撲、電路 ID（內部保存）、NOC、告警、責任人、回復步驟 |

下載 [專線驗收清單](https://github.com/viruskingkk/infra-gitbook/blob/main/20-cloud/labs/hybrid/acceptance.csv)，依自己公司的 SLA 填寫實測值。未執行實際專線、雲端資源、FRR 或故障切換測試，不能把參考架構標記為已驗收。

## 12. 官方參考資料

- [AWS Direct Connect](https://docs.aws.amazon.com/directconnect/latest/UserGuide/WorkingWithVirtualInterfaces.html) · [Private IP VPN](https://docs.aws.amazon.com/vpn/latest/s2svpn/private-ip-dx.html)
- [GCP Dedicated Interconnect](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/dedicated/provisioning-overview) · [Partner Interconnect](https://docs.cloud.google.com/network-connectivity/docs/interconnect/concepts/partner-overview)
- [Azure ExpressRoute](https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/hybrid-networking/expressroute-private-peering-connectivity) · [VPN coexistence](https://learn.microsoft.com/en-us/azure/expressroute/expressroute-howto-coexist-resource-manager)
- [Alibaba Express Connect BGP](https://www.alibabacloud.com/help/en/express-connect/user-guide/configure-and-manage-bgp)
- [Tencent Direct Connect](https://www-sg.tencentcloud.com/document/product/216/7557)
- [Huawei Enterprise Router + Direct Connect](https://support.huaweicloud.com/intl/en-us/bestpractice-er/er_03_0019.html)
- [FRRouting BGP](https://docs.frrouting.org/en/latest/bgp.html)
