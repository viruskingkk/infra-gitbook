# GCP：Compute Engine、GKE、Cloud Storage 與 IAM

## 閱讀前：專業名詞與縮寫解說

英文原名、中文解釋及使用情境如下；指令與參數保留原文。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| GKE | Google Kubernetes Engine | Google Cloud 託管 Kubernetes。 | Standard 或 Autopilot。 |
| GCP | Google Cloud Platform | Google 的雲端服務平台。 | Compute Engine、GKE、Cloud Interconnect。 |
| IAM | Identity and Access Management | 身分與存取管理；控制誰能對哪些資源做哪些操作。 | 限制 CI 帳號權限。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| VPC | Virtual Private Cloud | 虛擬私有雲網路；隔離雲端資源的邏輯網路。 | AWS VPC 是 regional，GCP VPC 是 global。 |
| Subnet | Subnet | 子網路；從大網段劃出的位址範圍。 | 例如 10.10.10.0/24。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| Cloud Router | Cloud Router | GCP 管理 BGP 動態路由的服務。 | 搭配 Interconnect VLAN attachment。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| VLAN | Virtual Local Area Network | 虛擬區域網路；二層邏輯分隔。 | 同一交換器劃分管理與應用網。 |
| L3 | Layer 3 / Network Layer | 網路層；以 IP 與路由跨網段傳輸。 | Router、IP route。 |
| NAT | Network Address Translation | 網路位址轉換；改寫封包 IP 等資訊。 | 私有 VM 經 NAT 連外。 |
| VPN | Virtual Private Network | 虛擬私人網路；透過邏輯通道連接網路或用戶。 | Site-to-Site IPsec VPN 連接 IDC。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |
| IDC | Internet Data Center | 資料中心／機房；集中放置伺服器及網路設備的場所。 | 台灣地端機房。 |
| Multi-cloud | Multi-cloud | 多雲；使用多個雲端供應商。 | 不一定每個應用都跨雲部署。 |
| Region | Region | 雲端地理區域；服務可用性與費用依區域。 | 選接近客戶且符合資料要求的區域。 |
| IPAM | IP Address Management | IP 位址管理；規劃、分配並防止網段重疊。 | IDC 與六雲分配不同 CIDR。 |
| L2 | Layer 2 / Data Link Layer | 資料鏈結層；在本地鏈路以 MAC 等資訊傳輸。 | Ethernet、VLAN、交換器。 |
| TCP | Transmission Control Protocol | 具連線、可靠與有序位元組傳輸的協定。 | HTTPS、DB 連線。 |
| SNAT | Source Network Address Translation | 來源位址轉換；改寫封包的來源 IP。 | Pod 出口可能以 node IP 顯示。 |
| IPsec | Internet Protocol Security | IP 層安全協定組；可提供驗證、完整性及加密。 | 公網上的加密 VPN。 |
| MACsec | Media Access Control Security | IEEE 802.1AE 二層鏈路安全機制。 | 在支援的專線鏈路加密，非端到端保證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** GCP 以 organization/folder/project 組織資源，VPC 為 global、subnet 為 regional；GKE 有 Standard 與 Autopilot 等運作模式。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

管理 VM 的 instance template、managed instance group、autoscaling 和 health check；GKE 不同模式的節點與權限控制有差異。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["IAM / Project"]
  N1["VPC"]
  N2["GCE / GKE"]
  N3["Cloud LB / Cloud SQL / GCS"]
  N4["Cloud Logging"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在授權 project 啟用必要 API、預算提醒，安裝 gcloud CLI 並登入。先確認 project，再以 sandbox 盤點 VM、GKE 與 subnet。

### 操作範例

```bash
gcloud auth list
gcloud config get-value project
gcloud compute instances list
gcloud container clusters list
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

GKE 使用 Workload Identity Federation for GKE 等受支援方式，避免將 service account key 放入 Pod。高併發時核對 autoscaling、quota、backend health、DB 與網路，而不只擴 VM。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認 VM/cluster 清冊、區域、backend health、監控、備份及計費。使用獲准測試資料，不公開 project metadata。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.cloud.google.com/sdk/docs/cheatsheet?hl=zh-tw)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 7. 從零建立企業私有網路及服務

本節是 Console 建置與驗收順序，不是無條件執行的自動部署腳本。雲端資源可能收費；先核對帳戶、區域、配額、價格與核准範圍。

架構順序：Organization / Project → Global VPC → Regional subnet → GCE/GKE → Cloud LB / Cloud SQL。

1. 建立 custom-mode VPC 與各 region 的 subnet，設定 dynamic routing mode（regional/global）及 firewall；Cloud NAT 搭配 Cloud Router，並非 AWS 型 route table 指向 NAT gateway。
2. Compute Engine 建立 instance template 與 regional managed instance group（依需求），設定健康檢查、service account、Shielded VM、OS Login/IAP 等核准管理方式。
3. GKE 規劃 node/Pod/Service IP、private access、Workload Identity Federation for GKE、node pool 及 load balancing；Standard/Autopilot 責任不同。
4. Cloud SQL 使用支援的 private connectivity 方案及 HA/backup；Cloud Storage 設 uniform bucket-level access、public access prevention（適用情況）及 lifecycle。

### 唯讀資源清冊與網路檢查

```bash
gcloud config get-value project
gcloud compute networks list
gcloud compute networks subnets list
gcloud compute routes list
gcloud compute interconnects list
gcloud compute interconnects attachments list
gcloud compute routers list
# 替換已核准 Cloud Router 名稱及區域
gcloud compute routers get-status LAB_ROUTER --region=asia-east1
```

CLI 需官方安裝、登入與適當 read-only 權限；LAB 名稱需替換。未執行建立或刪除雲資源。

## 8. Cloud Interconnect：地端 IDC 專線接入

```mermaid
flowchart LR
  A["IDC private LAN"] --> B["Firewall / CE router"]
  B --> C["Carrier circuit A / B"]
  C --> D["Cloud Interconnect edge"]
  D --> E["Cloud routing gateway / hub"]
  E --> F["Private VPC / VNet"]
  B -.-> V["Independent VPN"]
  V -.-> E
```

1. Dedicated Interconnect 由企業安排實體連接到 Google 接入點；Partner Interconnect 透過合作夥伴取得服務，通常以 pairing key 完成交付。先確認 L2/L3 partner 管理責任。
2. 在相容區域建立 Cloud Router，為每條連線建立 VLAN attachment，取得 VLAN、BGP peer IP/ASN 等參數，依產品流程配置或由 partner 配置 BGP。
3. 確認 Cloud Router 學到 IDC prefix，依 VPC dynamic routing mode 及 custom advertisement 決定傳播範圍；配置 firewall、私網 DNS forwarding 與回程。
4. 跨獨立 edge availability domain／接入點配置冗餘，按官方 SLA 拓撲設計；獨立 HA VPN 可作備援，HA VPN over Interconnect 是在專線上加密，並非獨立路徑。

### 驗收與故障排查

Cloud Router session 正常但 GKE 不通：查 regional/global route 可見性、secondary range 是否廣告、firewall、Pod IP/SNAT、DNS；Partner L3 模式部分 BGP policy 由 provider 管理。

先比對 route received/advertised、實際 forwarding table、回程、DNS、TCP 與 TLS，再執行業務 smoke test。專線未必加密，必要時採 TLS 或產品支援的 IPsec/MACsec。記錄電路 ID、主備路由、吞吐及 failover 實測時間（內部資料不要公開）。

- [完整混合雲專線與 BGP 實戰手冊](hybrid-network.md)
- [官方專線設定文件](https://docs.cloud.google.com/network-connectivity/docs/interconnect/how-to/dedicated/provisioning-overview)
- [多雲選型、IPAM 與成本](multi-cloud.md)

**驗證狀態：** 官方文件與參考步驟已整理，未在本次工作實際開通電路或建立雲端服務。
