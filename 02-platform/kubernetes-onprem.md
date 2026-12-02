# 地端 Kubernetes：從 Proxmox 到平台治理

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
