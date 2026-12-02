# 容器、Kubernetes 與平台工程｜名詞解說

每項保留英文常用名稱，提供中文白話解釋與實務例子。縮寫可能在不同產品有不同意思，請按文章語境閱讀。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 實際例子或注意事項 |
| --- | --- | --- | --- |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Container | Container | 隔離的執行程序環境，通常共用 host kernel。 | 不等同完整 VM。 |
| Dockerfile | Dockerfile | 定義容器映像建置步驟的文字檔。 | FROM、COPY、RUN。 |
| Docker Compose | Docker Compose | 以 YAML 描述單機多容器服務。 | Web、DB 與 network 一起啟動。 |
| Registry | Container registry | 映像倉庫；存放與分發容器 image。 | Harbor、ECR。 |
| Digest | Content digest | 內容雜湊；用來辨識特定 artifact 內容。 | sha256 比可變 tag 更適合固定版本。 |
| Pod | Pod | Kubernetes 最小調度單位，可含一個或多個容器。 | 同 Pod 容器共享網路 namespace。 |
| Node | Node | Kubernetes 工作節點或叢集節點。 | 實體機或 VM。 |
| Control Plane | Control Plane | 控制平面；管理 API、調度及叢集期望狀態。 | API Server、scheduler、controller、etcd。 |
| etcd | etcd | 分散式鍵值資料庫；Kubernetes 常用其保存控制平面狀態。 | etcd 備份不含所有 PV 資料。 |
| kubelet | kubelet | Kubernetes node agent；確保 Pod 容器按規格執行。 | 節點 NotReady 時檢查 kubelet。 |
| Deployment | Deployment | 管理無狀態應用副本及滾動更新的 Kubernetes 資源。 | 兩個 Web Pod。 |
| ReplicaSet | ReplicaSet | 確保指定數量 Pod 存在的控制器。 | 通常由 Deployment 管理。 |
| StatefulSet | StatefulSet | 提供穩定 Pod 識別、順序等能力的控制器。 | 資料庫部署仍需產品自己的複寫。 |
| DaemonSet | DaemonSet | 在符合條件的節點運行 Pod 的控制器。 | 每個節點的 log collector。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| EndpointSlice | EndpointSlice | 記錄 Service 後端端點及狀態的 Kubernetes 資源。 | 查服務無後端的原因。 |
| ClusterIP | ClusterIP | Kubernetes Service 的叢集內虛擬 IP。 | 一般不直接跨 WAN 存取。 |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |
| ConfigMap | ConfigMap | Kubernetes 非敏感配置資料資源。 | 應用設定檔。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| CNI | Container Network Interface | 容器網路介面規格；外掛配置 Pod 網路。 | Cilium、Calico 等。 |
| CSI | Container Storage Interface | 容器儲存介面規格。 | 讓 Kubernetes 使用雲端磁碟或其他儲存。 |
| PV | PersistentVolume | 持久卷；叢集的儲存資源。 | 可對應實體或雲端磁碟。 |
| PVC | PersistentVolumeClaim | 持久卷申請；工作負載提出的儲存需求。 | 由 StorageClass 或既有 PV 提供。 |
| StorageClass | StorageClass | 定義儲存供應方式及參數的資源。 | 指定 CSI provisioner。 |
| CRD | Custom Resource Definition | 自訂資源定義；擴充 Kubernetes API 類型。 | Operator 用 CRD 管理資料庫。 |
| CR | Custom Resource | 依自訂 API 定義建立的資源實例。 | 資料庫叢集的宣告式設定。 |
| Operator | Kubernetes Operator | 以控制器封裝應用維運知識的部署模式。 | 自動管理 DB 拓撲，仍需驗收。 |
| RBAC | Role-Based Access Control | 角色型存取控制；將權限依角色分配。 | 只允許 CI 在特定 namespace 部署。 |
| ServiceAccount | ServiceAccount | Kubernetes 工作負載身分。 | 不應一律綁定 cluster-admin。 |
| NetworkPolicy | NetworkPolicy | Kubernetes Pod 流量政策；須 CNI 支援才能執行。 | 限制 App 只能連指定 DB。 |
| PDB | Pod Disruption Budget | Pod 自願性中斷預算；限制特定驅逐操作的同時中斷量。 | 維護 drain 時保留可用副本，不防所有故障。 |
| HPA | Horizontal Pod Autoscaler | 依指標調整 Pod 副本數的控制器。 | CPU 或自訂 metrics 擴容。 |
| Probe | Probe | kubelet 對容器執行的健康探測。 | readiness/liveness/startup 用途不同。 |
| readiness | Readiness probe | 就緒探測；判定 Pod 是否應接受一般 Service 流量。 | 啟動完成才進入後端。 |
| liveness | Liveness probe | 存活探測；持續失敗可觸發容器重啟。 | 不要用不穩定外部 DB 當唯一重啟條件。 |
| startupProbe | Startup probe | 啟動探測；保護慢啟動容器，避免過早執行其他探測。 | 大型服務啟動階段。 |
| requests | Resource requests | 資源請求；調度與資源配置的重要基礎。 | CPU 100m 代表 0.1 CPU。 |
| limits | Resource limits | 資源上限；CPU 與記憶體限制效果不同。 | CPU 可能 throttling、記憶體可能 OOM。 |
| Taint | Taint | 節點上的調度限制標記。 | 專用 node pool 排除一般 Pod。 |
| Toleration | Toleration | Pod 容忍特定 taint 的設定。 | 允許但不保證被調度到指定節點。 |
| NodeSelector | Node selector | 以節點標籤限制 Pod 可被調度的位置。 | 選擇特定 node pool。 |
| Drain | Node drain | 將節點工作負載有序驅逐以利維護。 | 先檢查 PDB、容量及 local storage。 |
| Rollout | Rollout | 部署更新逐步推進的過程。 | kubectl rollout status 檢查進度。 |
| CrashLoopBackOff | CrashLoopBackOff | 容器反覆退出後，kubelet 延遲再次啟動的狀態。 | 先查 previous logs 與 exit code。 |
| ImagePullBackOff | ImagePullBackOff | 拉取 image 失敗後的退避重試狀態。 | 檢查 image tag、認證及網路。 |
| Pending | Pending | Pod 已接受但尚未完成容器設定或調度的階段。 | 查 Events、資源與 PVC。 |

[回到技術名詞索引](README.md)
