# Azure：VM、VNet、AKS、Blob 與 Entra ID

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
