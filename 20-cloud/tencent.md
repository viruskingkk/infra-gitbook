# 騰訊雲：CVM、VPC、TKE、COS 與 CAM

## 閱讀前：專業名詞與縮寫解說

英文原名、中文解釋及使用情境如下；指令與參數保留原文。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| VPC | Virtual Private Cloud | 虛擬私有雲網路；隔離雲端資源的邏輯網路。 | AWS VPC 是 regional，GCP VPC 是 global。 |
| CVM | Cloud Virtual Machine | 騰訊雲虛擬機。 | 運算節點。 |
| TKE | Tencent Kubernetes Engine | 騰訊雲 Kubernetes 平台。 | 容器編排。 |
| CAM | Cloud Access Management | 騰訊雲存取管理。 | 角色、策略與臨時憑證。 |
| COS | Cloud Object Storage | 騰訊雲物件儲存。 | 資料與備份。 |
| CCN | Cloud Connect Network | 騰訊雲雲聯網。 | 管理多 VPC 與支援的地端連接。 |
| CLB | Cloud Load Balancer / Classic Load Balancer | 騰訊雲 CLB 為 Cloud Load Balancer；其他平台也有 Classic Load Balancer。 | 辨別產品。 |
| SG | Security Group | 安全群組；雲端資源的流量規則，常為有狀態。 | 只允許 LB 到 App 的 8080。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| Direct Connect | Direct Connect | AWS、騰訊雲及華為雲等使用的專線產品名稱，各自架構不同。 | 依平台選擇接入元件。 |
| IDC | Internet Data Center | 資料中心／機房；集中放置伺服器及網路設備的場所。 | 台灣地端機房。 |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| Prefix | Network prefix | 網路前綴；表示一段可路由的 IP 範圍。 | 10.10.0.0/16。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| CBS | Cloud Block Storage | 騰訊雲區塊儲存。 | CVM 磁碟。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| Multi-cloud | Multi-cloud | 多雲；使用多個雲端供應商。 | 不一定每個應用都跨雲部署。 |
| Region | Region | 雲端地理區域；服務可用性與費用依區域。 | 選接近客戶且符合資料要求的區域。 |
| AZ | Availability Zone | 可用區；區域內的故障域，隔離方式依平台。 | 兩台 VM 分散至不同 AZ。 |
| IPAM | IP Address Management | IP 位址管理；規劃、分配並防止網段重疊。 | IDC 與六雲分配不同 CIDR。 |
| VLAN | Virtual Local Area Network | 虛擬區域網路；二層邏輯分隔。 | 同一交換器劃分管理與應用網。 |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| NAT | Network Address Translation | 網路位址轉換；改寫封包 IP 等資訊。 | 私有 VM 經 NAT 連外。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Tencent Cloud CVM 為雲主機、TKE 為容器平台、COS 為物件儲存、CAM 管理身份與權限。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

CLB、SG、路由與容器網路需一起驗證；CVM 與 TKE 的故障域及 node pool 資源不可只用容器數判斷。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["CAM"]
  N1["VPC / Subnet"]
  N2["CVM / TKE"]
  N3["CLB / DB / COS"]
  N4["CLS"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

依官方安裝 TCCLI，使用已核准 profile，確認 region。先讀取 CVM 清冊，不執行建立或刪除。

### 操作範例

```bash
tccli --version
tccli cvm DescribeInstances --region ap-guangzhou
# region 依實際 sandbox 更換
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

TKE 依支援模式配置 Kubernetes RBAC、CAM role、CNI、CBS/CSI、CLB、CLS；管理 COS policy、版本與生命週期。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認 CVM、TKE、CLB backend 健康、權限、容量、備份及費用；公開教學只用虛構 ID。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www-sg.tencentcloud.com/document/product/1013/52425)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 7. 從零建立企業私有網路及服務

本節是 Console 建置與驗收順序，不是無條件執行的自動部署腳本。雲端資源可能收費；先核對帳戶、區域、配額、價格與核准範圍。

架構順序：CAM → VPC/subnet → CVM/TKE → CLB/TencentDB/COS。

1. VPC 規劃 subnet/AZ、route、SG、NAT/EIP；CLB public/internal 按流向及 backend health 配置。
2. CVM 使用支援 image、CBS、CAM role 與私有管理通道；TKE 設 cluster networking、node pool、RBAC 與 CSI。
3. TencentDB 及 COS 選擇私網存取、備份、加密、最小權限及保留；CLS/Cloud Monitor 驗證可觀測性。

### 唯讀資源清冊與網路檢查

```bash
tccli vpc DescribeVpcs --region ap-guangzhou
tccli vpc DescribeSubnets --region ap-guangzhou
tccli cvm DescribeInstances --region ap-guangzhou
# Direct Connect Console：Connection / Dedicated Tunnel / Gateway / CCN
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

1. 向支援接入商申請 Direct Connect connection，完成電路與接入端交付。
2. 建立 Dedicated Tunnel 並關聯 Direct Connect Gateway（VPC 或 CCN-based 依架構）；配置 VLAN、互聯 IP、BGP routing/ASN。
3. 對 CCN 拓撲核對 VPC attachment、IDC prefix publication 及 CCN route table；依 gateway 類型、建立時間與模式確認路由行為。
4. 規劃第二獨立 connection/tunnel 及支援的 VPN/CCN 備援，驗證雙向選路、頻寬及 failover。

### 驗收與故障排查

專線 tunnel up 但 VPC 無 IDC route：查 BGP 學習、gateway prefix publication、CCN route enablement、VPC route 與 SG；不可直接套用不同年代的 gateway 行為。

先比對 route received/advertised、實際 forwarding table、回程、DNS、TCP 與 TLS，再執行業務 smoke test。專線未必加密，必要時採 TLS 或產品支援的 IPsec/MACsec。記錄電路 ID、主備路由、吞吐及 failover 實測時間（內部資料不要公開）。

- [完整混合雲專線與 BGP 實戰手冊](hybrid-network.md)
- [官方專線設定文件](https://www-sg.tencentcloud.com/document/product/216/7557)
- [多雲選型、IPAM 與成本](multi-cloud.md)

**驗證狀態：** 官方文件與參考步驟已整理，未在本次工作實際開通電路或建立雲端服務。
