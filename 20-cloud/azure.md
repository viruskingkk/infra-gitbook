# Azure：VM、VNet、AKS、Blob 與 Entra ID

## 閱讀前：專業名詞與縮寫解說

英文原名、中文解釋及使用情境如下；指令與參數保留原文。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| VNet | Virtual Network | Azure 的虛擬網路。 | Azure hub/spoke 架構的網路容器。 |
| AKS | Azure Kubernetes Service | Azure 託管 Kubernetes。 | 與 VNet 及身分服務整合。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| Peering | Peering | 網路對等互連，具體規則依產品。 | 不一定可任意 transit。 |
| ExpressRoute | Azure ExpressRoute | Azure 私有專線連接服務。 | 透過 private peering 接入 VNet。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| NSG | Network Security Group | Azure 網路安全群組；依規則控制流量。 | NIC/subnet 的允許及拒絕規則。 |
| Circuit | Circuit | 電路；電信商或雲端交付的專線資源。 | 核對 ID、速率、實體路徑。 |
| Private DNS | Private DNS | 私有 DNS；只在授權內網解析內部名稱。 | 雲端解析 IDC DB 名稱。 |
| Resolver | DNS resolver | 解析器；替用戶端處理 DNS 查詢。 | 轉送指定網域至企業 DNS。 |
| UDR | User-Defined Route | Azure 使用者定義路由。 | 指定流量經 NVA。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| Prefix | Network prefix | 網路前綴；表示一段可路由的 IP 範圍。 | 10.10.0.0/16。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| Private Endpoint | Private Endpoint | 透過私網機制存取服務的端點。 | 通常需搭配私有 DNS。 |
| Private peering | Private peering | 專線私有網路對等連線。 | Azure ExpressRoute。 |
| Multi-cloud | Multi-cloud | 多雲；使用多個雲端供應商。 | 不一定每個應用都跨雲部署。 |
| Region | Region | 雲端地理區域；服務可用性與費用依區域。 | 選接近客戶且符合資料要求的區域。 |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| IPAM | IP Address Management | IP 位址管理；規劃、分配並防止網段重疊。 | IDC 與六雲分配不同 CIDR。 |
| WAN | Wide Area Network | 廣域網路；連接不同地理位置的網路。 | 跨機房或跨雲專線。 |
| VLAN | Virtual Local Area Network | 虛擬區域網路；二層邏輯分隔。 | 同一交換器劃分管理與應用網。 |
| L4 | Layer 4 / Transport Layer | 傳輸層；TCP/UDP 提供端點間傳輸。 | NLB 依連線資訊轉送。 |
| L7 | Layer 7 / Application Layer | 應用層；理解應用協定與內容。 | ALB 依 HTTP host/path 路由。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Azure 資源依 tenant、subscription、resource group 與 region 管理；Entra ID 提供身分服務，Azure RBAC 控制資源權限。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Azure Load Balancer 與 Application Gateway 不同；AKS 的網路模式、private cluster 與 managed identity 依方案配置。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Entra ID"]
  N1["Subscription / RG"]
  N2["VNet"]
  N3["VM / AKS"]
  N4["Storage / Azure Monitor"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

安裝 Azure CLI，於授權 tenant 登入並指定 sandbox subscription；建立前檢查 resource group、quota、網路、資源 SKU 與成本。

### 操作範例

```bash
az account show --query '{name:name,id:id}' -o table
az group list -o table
az vm list -d -o table
az aks list -o table
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

使用 managed identity/workload identity、NSG、Azure Policy、Backup 與 Monitor。Windows VM 可用已授權的管理通道，避免公開 RDP。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

檢查 subscription、RG、VM health、AKS RBAC、磁碟加密、備份及預算。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://learn.microsoft.com/en-us/cli/azure/vm?view=azure-cli-latest)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 7. 從零建立企業私有網路及服務

本節是 Console 建置與驗收順序，不是無條件執行的自動部署腳本。雲端資源可能收費；先核對帳戶、區域、配額、價格與核准範圍。

架構順序：Entra ID → Subscription / Resource Group → Hub VNet → Spoke → VM/AKS。

1. 規劃 hub/spoke VNet 與 GatewaySubnet（大小依 gateway SKU 官方要求）；VNet peering 不具任意 transit routing，gateway transit/remote gateway 與 UDR 需依架構配置。
2. VM 建立 NIC、NSG、managed disk、managed identity，管理採 Bastion 或受控私網；Azure Load Balancer 為 L4，Application Gateway 提供 L7。
3. AKS 選擇 Azure CNI 模式與 IP 計畫，配置 private cluster、managed identity/workload identity、ACR 授權；Private Endpoint 需相符 private DNS。
4. Azure Database、Blob 等服務使用受支援私網 endpoint、備份、加密、RBAC 與 Azure Monitor；關閉不需要的 public network access。

### 唯讀資源清冊與網路檢查

```bash
az account show -o table
az network vnet list -o table
az network express-route list -o table
az network vnet-gateway list -o table
# 替換資源群組及 circuit
az network express-route peering list -g LAB_RG --circuit-name LAB_CIRCUIT -o table
```

CLI 需官方安裝、登入與適當 read-only 權限；LAB 名稱需替換。未執行建立或刪除雲資源。

## 8. ExpressRoute：地端 IDC 專線接入

```mermaid
flowchart LR
  A["IDC private LAN"] --> B["Firewall / CE router"]
  B --> C["Carrier circuit A / B"]
  C --> D["ExpressRoute edge"]
  D --> E["Cloud routing gateway / hub"]
  E --> F["Private VPC / VNet"]
  B -.-> V["Independent VPN"]
  V -.-> E
```

1. 建立 ExpressRoute circuit，與 connectivity provider 交換 service key 完成 provisioning；核對 peering location、SKU、頻寬與 provider status。
2. 設定 Azure private peering 的 VLAN、primary/secondary peer subnet 與 ASN；兩條 BGP session 依 provider 責任配置。Microsoft peering 與 private peering 的目的不同。
3. 建立 ExpressRoute virtual network gateway（或相容 Virtual WAN 方案），將 circuit 與 VNet 連接；核對 gateway、spoke peering、UDR、NSG 與 private DNS resolver。
4. 支援情況下建立 S2S VPN coexistence。相同 prefix 的 ExpressRoute 通常優先，但最長 prefix match 仍需檢查；單一 circuit 內冗餘不等同兩個獨立接入城市。

### 驗收與故障排查

ExpressRoute 正常但 private endpoint 無法解析：查 DNS Private Resolver、zone link、條件轉送及 endpoint IP；路由問題查 effective routes、gateway route propagation 與 NVA 回程。

先比對 route received/advertised、實際 forwarding table、回程、DNS、TCP 與 TLS，再執行業務 smoke test。專線未必加密，必要時採 TLS 或產品支援的 IPsec/MACsec。記錄電路 ID、主備路由、吞吐及 failover 實測時間（內部資料不要公開）。

- [完整混合雲專線與 BGP 實戰手冊](hybrid-network.md)
- [官方專線設定文件](https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/hybrid-networking/expressroute-private-peering-connectivity)
- [多雲選型、IPAM 與成本](multi-cloud.md)

**驗證狀態：** 官方文件與參考步驟已整理，未在本次工作實際開通電路或建立雲端服務。
