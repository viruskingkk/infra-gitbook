# Kubernetes 集群管理：HA 控制平面、Node Pool、擴縮容與升級

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 名詞備註
| 縮寫／詞彙 | 全名／中文 | 功能 |
|---|---|---|
| CP | Control Plane，控制平面 | API、排程、控制器及狀態協調 |
| etcd | 分散式 KV 儲存 | Kubernetes 控制平面狀態 |
| CNI / CSI | Container Network / Storage Interface | 容器網路／儲存介面 |
| Cordon | 禁止一般新 Pod 調度 | 不會自動移除既有 Pod |
| Drain | 疏散節點 | 按適用規則驅逐 Pod |
| PDB | Pod Disruption Budget，自願中斷預算 | 限制經 eviction 的自願中斷 |
| HPA | Horizontal Pod Autoscaler | 調整應用 Pod 副本 |
| Node autoscaling | 節點自動擴縮 | 依調度需求調整節點容量 |
| Version skew | 版本差距政策 | 元件版本相容限制 |

## 2. HA 架構及地端安裝設計
```mermaid
flowchart TD
  L["Stable API endpoint / LB"] --> A["CP A + etcd member"]
  L --> B["CP B + etcd member"]
  L --> C["CP C + etcd member"]
  A <-->|Raft| B
  B <-->|Raft| C
  L --> W1["Worker pool A"]
  L --> W2["Worker pool B"]
  W1 --> P1["Application replicas"]
  W2 --> P2["Application replicas"]
  P1 --> S["CSI storage"]
  P2 --> S
```

Stacked etcd：控制平面與 etcd 在同節點，節點故障會同時減少兩種容量；external etcd：可分離故障域及管理，增加節點與運維負擔。正式 kubeadm HA 選擇固定版本、容器 runtime、穩定 controlPlaneEndpoint、相容 CNI、Pod/Service CIDR、PKI、DNS/NTP、跨宿主機配置。按官方 HA 安裝流程依序建立首個 control plane、加入其餘 control plane、加入 worker；join token、certificate key 不進 Git。不可把三個 control-plane VM 放在唯一實體主機當作三故障域。託管 EKS/GKE/AKS/ACK/TKE/CCE 按供應商支援管理控制平面、升級及 node pool。

## 3. 每日唯讀巡檢
```bash
kubectl config current-context
kubectl get --raw='/readyz?verbose'
kubectl get nodes -o wide
kubectl get pods -A
kubectl get pdb -A
kubectl get events -A --sort-by=.metadata.creationTimestamp
kubectl get storageclass
kubectl get pvc -A
kubectl top nodes
kubectl top pods -A
```

top 需要 Metrics API；缺少指標不等於 CPU 為零。API readyz、Node Ready、Pod Ready、EndpointSlice、業務 smoke test 是不同層級。不要公開 node/IP/event/secret 詳細資料。

## 4. 可操作 Lab：三節點 kind 與 PDB
下載 [kind.yaml](https://github.com/viruskingkk/infra-gitbook/blob/main/29-cluster-management/examples/kind.yaml)、[web-pdb.yaml](https://github.com/viruskingkk/infra-gitbook/blob/main/29-cluster-management/examples/web-pdb.yaml)。需要 Docker、kind、kubectl、本機資源及可取得 image。此 Lab 一個 control plane、兩個 worker，並不模擬真正的三控制平面 HA。
```bash
kind create cluster --name handbook-cluster --config kind.yaml
test "$(kubectl config current-context)" = kind-handbook-cluster || exit 1
kubectl apply -f web-pdb.yaml
kubectl -n cluster-lab rollout status deploy/web --timeout=180s
kubectl -n cluster-lab get pods -o wide
kubectl -n cluster-lab get pdb
kubectl -n cluster-lab port-forward svc/web 8080:80
```

另開終端 curl http://127.0.0.1:8080/。三個 replica 分散在兩個 worker，PDB minAvailable=2。確認三個 Ready 再維護一個 worker；使用 preferred 分散，不保證每個 worker 的 Pod 數完全相同。
```bash
test "$(kubectl config current-context)" = kind-handbook-cluster || exit 1
kubectl cordon handbook-cluster-worker
kubectl drain handbook-cluster-worker --ignore-daemonsets --timeout=120s
kubectl -n cluster-lab get pods -o wide
kubectl -n cluster-lab get pdb
# 完成或 drain 失敗且評估後，恢復調度
kubectl uncordon handbook-cluster-worker
kubectl -n cluster-lab rollout status deploy/web --timeout=180s
```

若 PDB、local data、容量或 unmanaged pod 阻塞，停止並檢查，勿加 --force、--disable-eviction 或 --delete-emptydir-data 盲目略過。Drain 失敗可能已疏散部分 Pod，應查實際狀態。PDB 不能避免物理機突然故障或所有類型的刪除，也不是保證永不斷線。完成後核對 Lab context，再以 kind delete cluster --name handbook-cluster 清理（會刪該 Lab）。本次未啟動 kind。

## 5. 正式升級與 Node Pool 生命週期
先查支援版本與 version skew、API deprecation、CNI/CSI、Ingress/Gateway、CRD、Operator、備份還原及預演。kubeadm 依版本官方流程控制平面先分批升級，worker 再逐台維護；不能直接跨多個不支援 minor 版本。託管平台依服務升級流程，不能在託管 control plane 執行 kubeadm。每批確保 quorum、PDB、剩餘資源、儲存及業務健康，失敗先停下一批。版本降級未必支援，事前設計 recovery，不能把 rollout undo 當作 Kubernetes cluster 降版。

參考：[kubeadm HA](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/high-availability/)、[升級](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/)、[PDB](https://kubernetes.io/docs/tasks/run-application/configure-pdb/)、[安全 drain](https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/)。
