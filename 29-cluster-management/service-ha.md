# Linux 與 Windows 服務集群：Pacemaker、Corosync、WSFC

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 術語表
| 名詞 | 全名／中文 | 作用 |
|---|---|---|
| Pacemaker | Linux HA 資源管理器 | 管理資源狀態、placement 與切換 |
| Corosync | 集群通訊引擎 | 成員通訊與 quorum |
| pcs | Pacemaker/Corosync 管理 CLI | 查詢、配置集群 |
| Resource agent | 資源代理 | 啟動、停止、監控應用資源 |
| VIP | Virtual IP，虛擬 IP | 受控的服務入口（支援拓撲） |
| STONITH | 節點 fencing | 阻止故障節點繼續存取資源 |
| WSFC | Windows Server Failover Clustering | Windows 叢集與角色故障移轉 |
| Witness | 見證者 | 參與 quorum 仲裁 |
| CSV | Cluster Shared Volumes | 支援角色共用的集群儲存卷 |

## 2. 架構與使用情境
```mermaid
flowchart TD
  U["Clients"] --> V["VIP / Cluster role endpoint"]
  V --> A["Active application"]
  V -.-> B["Standby application"]
  C["Cluster manager + quorum"] --> A
  C --> B
  C --> F["Supported fencing / isolation"]
  A --> D["Application data storage"]
  B -.-> D
```

適用需固定服務角色、受控資源順序及故障移轉的傳統服務。共享磁碟必須使用產品支援的鎖定／集群檔案系統及 fencing；不能讓兩台 VM 隨意同寫一個普通 filesystem。應用資料庫若有自己的 HA，先定義誰擁有寫入權及切換責任，不疊兩個互相競爭的 failover controller。

## 3. Linux 安裝及設定順序
用獨立 RHEL 相容測試環境，依 OS、授權、repo 與官方支援版本取得 pacemaker、corosync、pcs、fence agents。配置 DNS/NTP、專用帳號、cluster communication、防火牆及受支援 fencing。先建立成員並驗證 quorum，再配置簡單測試服務 resource、monitor interval、VIP（網路支援）、order/colocation（順序與同置規則），最後測試 fencing。測試不可跳過 fencing 或在正式主機使用沒有驗證的電源操作。

```bash
pcs status
pcs quorum status
pcs resource status
pcs stonith status
corosync-quorumtool -s
```

上列為既有 Lab 的唯讀查詢，CLI 隨版本有所不同。若 resource failed，先查實際服務、操作 timeout、agent、dependency、node health 及 fencing 狀態。不要未理解 failcount 就反覆 cleanup、強行 promote 或停止 stonith。

## 4. Windows Server Failover Clustering
於隔離且合法授權的 Windows Server VM 建立兩台或多台節點及支援的 storage、network、AD/identity（依 workload 與版本）。安裝 Failover Clustering 功能，透過 Failover Cluster Manager 或 PowerShell 執行完整建置前 validation；選適合的 witness（file share、disk 或 cloud witness，依支援條件）。Witness 不等於額外計算節點或業務資料副本。
```powershell
# 既有授權 Lab；需安裝 FailoverClusters 模組
Import-Module FailoverClusters
Get-Cluster
Get-ClusterNode
Get-ClusterGroup
Get-ClusterResource
Get-ClusterQuorum
```

Test-Cluster 的完整測試可能影響線上 storage/workload，應於新建 Lab 或核准窗口執行；不能任意對 Production 運行所有測試。建立測試 role 後驗證正常啟停、node maintenance、failover、DNS、client reconnect、資料完整性。SQL Server/Hyper-V 等角色有專屬支援矩陣。

## 5. 異常與驗收
先查 cluster membership、quorum、resource owner、storage/network、fencing/witness 與業務。若兩側均顯示擁有 writer 或失去仲裁，先隔離舊 writer 並依核准 DR 執行；不可為求快速恢復而任意強制啟動資源。故障演練要記錄實際 RTO/RPO 與回切。
參考：[Red Hat Pacemaker](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/8/html/configuring_and_managing_high_availability_clusters/assembly_getting-started-with-pacemaker-configuring-and-managing-high-availability-clusters)、[Windows quorum witness](https://learn.microsoft.com/en-us/windows-server/failover-clustering/what-is-quorum-witness)。
