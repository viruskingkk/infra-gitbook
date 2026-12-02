# 華為雲：ECS、CCE、EVS、OBS 與 IAM

> **學習目標：** Huawei Cloud 以 IAM、project、region 管理資源；ECS/EVS 提供主機與磁碟，CCE 為容器服務，OBS 為物件儲存。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

CCE 的網路、node pool 與儲存類型依叢集規格而異。IAM 資源權限與 Kubernetes RBAC 都需要檢查。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["IAM / Project"]
  N1["VPC"]
  N2["ECS / CCE"]
  N3["ELB / RDS / OBS"]
  N4["Cloud Eye / LTS"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

登入已核准 sandbox 的 Huawei Cloud Console，進入 ECS / CCE 清冊。API Explorer 可依實際 region/project 產生簽署請求，避免自行拼接簽名或在文件放 AK/SK。

### 操作範例

```bash
kubectl config current-context
kubectl get nodes -o wide
# 使用 CCE console 下載的受控 kubeconfig；不要輸出 kubeconfig 內容
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

以官方 CCE API 的 List Clusters/List Nodes 查詢資源；設定 EVS/OBS 備份、ELB 健康檢查、LTS 與 Cloud Eye 告警。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

核對 project ID、region、node pool、CNI/CSI、ELB、IAM 與備份。不要把 kubeconfig 或 API 憑證提交 Git。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://support.huaweicloud.com/intl/en-us/api-cce/cce_02_0239.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 7. 從零建立企業私有網路及服務

本節是 Console 建置與驗收順序，不是無條件執行的自動部署腳本。雲端資源可能收費；先核對帳戶、區域、配額、價格與核准範圍。

架構順序：IAM / Project → VPC → ECS/CCE → ELB/RDS/OBS。

1. 確認 project/region、VPC CIDR、subnet、route、SG 與 NAT/EIP；以 ELB 區分 public/private 入口。
2. ECS 配 EVS 加密與私有管理；CCE 規劃 node pool、CNI/CSI、容器網段、RBAC 與 workload credentials（依支援版本）。
3. OBS 使用私有 bucket、最小 IAM、版本及 lifecycle；RDS 私網備份與 Cloud Eye/LTS 監控。

### 唯讀資源清冊與網路檢查

```bash
# Huawei Console / API Explorer：先確認 region、project 與權限
# 讀取 VPC、subnet、route、Direct Connect connection、VIF
# 讀取 Enterprise Router attachment 及 route table
kubectl config current-context
kubectl get nodes -o wide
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

1. 完成 Direct Connect connection 後，建立 Virtual Gateway 與 Virtual Interface，設定點對點 IP、VLAN、BGP ASN（以產品顯示為準）及路由模式。
2. 單 VPC 與多 VPC 的接入模式不同；若用 Enterprise Router，建立支援的 Virtual Gateway attachment 及 VPC attachment，核對 association/propagation。Global DC Gateway 模式需另依官方文件。
3. 設定 IDC 回程 prefix、VPC route、SG/ACL；測試 BGP、私網 DNS 與實際 app。
4. 雙 Direct Connect 或 VPN 備援需依 ER/gateway 支援拓撲，確認 route policy、ECMP 或主備、頻寬及回切。

### 驗收與故障排查

VIF Established 但跨 VPC 失敗：查 ER route table attachment propagation、VPC 回程 route、virtual interface remote subnet/BGP、SG。

先比對 route received/advertised、實際 forwarding table、回程、DNS、TCP 與 TLS，再執行業務 smoke test。專線未必加密，必要時採 TLS 或產品支援的 IPsec/MACsec。記錄電路 ID、主備路由、吞吐及 failover 實測時間（內部資料不要公開）。

- [完整混合雲專線與 BGP 實戰手冊](hybrid-network.md)
- [官方專線設定文件](https://support.huaweicloud.com/intl/en-us/bestpractice-er/er_03_0019.html)
- [多雲選型、IPAM 與成本](multi-cloud.md)

**驗證狀態：** 官方文件與參考步驟已整理，未在本次工作實際開通電路或建立雲端服務。
