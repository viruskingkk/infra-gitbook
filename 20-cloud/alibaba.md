# 阿里雲：ECS、VPC、ACK、OSS 與 RAM

> **學習目標：** Alibaba Cloud 的 ECS 提供 VM、ACK 提供容器叢集、OSS 提供物件儲存，RAM 為身份及權限管理。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

VPC 與 vSwitch 需規劃 region/zone；SLB 產品家族不同模式需核對 listener、健康檢查及網路。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["RAM"]
  N1["VPC / vSwitch"]
  N2["ECS / ACK"]
  N3["SLB / RDS / OSS"]
  N4["SLS / CloudMonitor"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

從官方安裝 Alibaba Cloud CLI，採已核准的 RAM role/STS profile，確認 region 與 profile。使用 console/CLI 先讀取 ECS 清冊。

### 操作範例

```bash
aliyun version
aliyun ecs DescribeInstances --RegionId cn-hangzhou --region cn-hangzhou
# region 需換成自己的授權 sandbox
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

ACK 依實際模式管理 node pool、Terway/其他支援網路、CSI、SLB 與 workload identity；OSS 設私有 bucket、保留與加密。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

檢查 RAM policy、ECS/ACK 清冊、vSwitch IP、SLB target health、監控與備份。不同站點可能有合規或服務差異。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.alibabacloud.com/help/en/ecs/developer-reference/create-and-manage-an-ecs-instance-by-using-cli-commands/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 7. 從零建立企業私有網路及服務

本節是 Console 建置與驗收順序，不是無條件執行的自動部署腳本。雲端資源可能收費；先核對帳戶、區域、配額、價格與核准範圍。

架構順序：RAM → VPC/vSwitch → ECS/ACK → ALB/RDS/OSS。

1. 建立 VPC 與跨 zone vSwitch，依 workload 分 app/data/management；確認 route table、security group、EIP、Internet NAT/SNAT。
2. ECS 選 image、系統碟/資料碟及 RAM role；透過核准堡壘機/管理通道存取，ALB/SLB 依 listener 與 backend health 選擇。
3. ACK 依版本選 node pool、Terway/支援 CNI、Pod IP、CSI、private API 及工作負載身分；分開 RAM 與 Kubernetes RBAC。
4. RDS、OSS 設私網、備份、加密、ACL/policy、lifecycle，SLS/CloudMonitor 收集服務與告警。

### 唯讀資源清冊與網路檢查

```bash
aliyun vpc DescribeVpcs --RegionId cn-hangzhou --region cn-hangzhou
aliyun vpc DescribeVSwitches --RegionId cn-hangzhou --region cn-hangzhou
# Express Connect Console：Physical Connection、VBR、BGP、CEN route table
```

CLI 需官方安裝、登入與適當 read-only 權限；LAB 名稱需替換。未執行建立或刪除雲資源。

## 8. Express Connect：地端 IDC 專線接入

```mermaid
flowchart LR
  A["IDC private LAN"] --> B["Firewall / CE router"]
  B --> C["Carrier circuit A / B"]
  C --> D["Express Connect edge"]
  D --> E["Cloud routing gateway / hub"]
  E --> F["Private VPC / VNet"]
  B -.-> V["Independent VPN"]
  V -.-> E
```

1. 與接入商完成 Express Connect physical connection，建立對應 VBR、VLAN、雙端互聯 IP；核對接入站點及 region。
2. 在 VBR 設定 BGP group/peer、ASN 與核准路由；地端 CE 使用相符配置，確認鄰居及 prefix。
3. 以支援的 CEN Transit Router/VBR attachment 或其他官方拓撲接入 VPC，核對 route learning/advertisement、VPC return route 與跨網段防火牆。
4. 冗餘 physical connection/VBR 及 VPN Gateway 規劃需確認各區域支援；特別注意 BGP 與 CEN 路由重新廣告形成迴圈。

### 驗收與故障排查

VBR BGP 已學到 IDC 路由但 ECS 不通：查 CEN transit router association、route propagation、VBR route、VPC 路由表及 SG；確認沒有相同 CIDR。

先比對 route received/advertised、實際 forwarding table、回程、DNS、TCP 與 TLS，再執行業務 smoke test。專線未必加密，必要時採 TLS 或產品支援的 IPsec/MACsec。記錄電路 ID、主備路由、吞吐及 failover 實測時間（內部資料不要公開）。

- [完整混合雲專線與 BGP 實戰手冊](hybrid-network.md)
- [官方專線設定文件](https://www.alibabacloud.com/help/en/express-connect/user-guide/configure-and-manage-bgp)
- [多雲選型、IPAM 與成本](multi-cloud.md)

**驗證狀態：** 官方文件與參考步驟已整理，未在本次工作實際開通電路或建立雲端服務。
