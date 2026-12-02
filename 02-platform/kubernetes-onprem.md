# 地端 Kubernetes：從 Proxmox 到平台治理

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |
| CNI | Container Network Interface | 容器網路介面規格；外掛配置 Pod 網路。 | Cilium、Calico 等。 |
| NetworkPolicy | NetworkPolicy | Kubernetes Pod 流量政策；須 CNI 支援才能執行。 | 限制 App 只能連指定 DB。 |
| PoC | Proof of Concept | 概念驗證；用小規模測試確認技術可行性。 | 在採購專線前先驗證需求。 |
| etcd | etcd | 分散式鍵值資料庫；Kubernetes 常用其保存控制平面狀態。 | etcd 備份不含所有 PV 資料。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| CSI | Container Storage Interface | 容器儲存介面規格。 | 讓 Kubernetes 使用雲端磁碟或其他儲存。 |
| RBAC | Role-Based Access Control | 角色型存取控制；將權限依角色分配。 | 只允許 CI 在特定 namespace 部署。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


## 參考架構（設計方案）

地端 Kubernetes 不只是建立叢集，而是建立一套可營運的平台。以下為可用於 Lab 與企業 PoC 的設計，並非宣稱任何特定公司的既有架構。

```mermaid
graph TD
  API[API Endpoint / LB] --> CP[Control Plane x3]
  CP --> W[Worker Pool]
  W --> CNI[Network / CNI]
  W --> CSI[Storage / CSI]
  W --> APP[Namespace / Workloads]
  P[Proxmox - physical failure domains] --> CP
  P --> W
```

三個控制平面節點應跨獨立實體故障域，避免單台虛擬化宿主故障造成 etcd quorum 喪失。API endpoint 及儲存也要排除單點。

## PoC 順序

1. 盤點主機、VLAN、DNS、NTP、IP、儲存及備援容量。
2. 評估 kubeadm、RKE2 等方案及升級、維護責任。
3. 驗證 CNI、CSI、Ingress、API LB、證書及監控。
4. 定義 RBAC、Namespace、Quota、NetworkPolicy 與 secret 流程。
5. 驗證節點故障、部署、回滾、備份與復原。

```bash
kubectl config current-context
kubectl get nodes -o wide
kubectl get pods -A
kubectl get storageclass
kubectl get networkpolicy -A
kubectl auth can-i create deployments -n demo-stage
```

以上查詢需使用獲准的 context；NetworkPolicy 實際隔離能力取決於 CNI 支援及規則配置。Namespace 不等於硬性租戶安全邊界，依風險選擇獨立叢集。

延伸：[CI/CD 與權責](cicd-rbac.md)、[復原驗證](../04-reliability/backup-dr.md)。
