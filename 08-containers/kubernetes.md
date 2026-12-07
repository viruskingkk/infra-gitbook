# Kubernetes 基礎與 kubectl 操作

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| Pod | Pod | Kubernetes 最小調度單位，可含一個或多個容器。 | 同 Pod 容器共享網路 namespace。 |
| Deployment | Deployment | 管理無狀態應用副本及滾動更新的 Kubernetes 資源。 | 兩個 Web Pod。 |
| EndpointSlice | EndpointSlice | 記錄 Service 後端端點及狀態的 Kubernetes 資源。 | 查服務無後端的原因。 |
| Probe | Probe | kubelet 對容器執行的健康探測。 | readiness/liveness/startup 用途不同。 |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |
| requests | Resource requests | 資源請求；調度與資源配置的重要基礎。 | CPU 100m 代表 0.1 CPU。 |
| limits | Resource limits | 資源上限；CPU 與記憶體限制效果不同。 | CPU 可能 throttling、記憶體可能 OOM。 |
| Registry | Container registry | 映像倉庫；存放與分發容器 image。 | Harbor、ECR。 |
| Node | Node | Kubernetes 工作節點或叢集節點。 | 實體機或 VM。 |
| kubelet | kubelet | Kubernetes node agent；確保 Pod 容器按規格執行。 | 節點 NotReady 時檢查 kubelet。 |
| ReplicaSet | ReplicaSet | 確保指定數量 Pod 存在的控制器。 | 通常由 Deployment 管理。 |
| StatefulSet | StatefulSet | 提供穩定 Pod 識別、順序等能力的控制器。 | 資料庫部署仍需產品自己的複寫。 |
| ConfigMap | ConfigMap | Kubernetes 非敏感配置資料資源。 | 應用設定檔。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| PDB | Pod Disruption Budget | Pod 自願性中斷預算；限制特定驅逐操作的同時中斷量。 | 維護 drain 時保留可用副本，不防所有故障。 |
| readiness | Readiness probe | 就緒探測；判定 Pod 是否應接受一般 Service 流量。 | 啟動完成才進入後端。 |
| liveness | Liveness probe | 存活探測；持續失敗可觸發容器重啟。 | 不要用不穩定外部 DB 當唯一重啟條件。 |
| startupProbe | Startup probe | 啟動探測；保護慢啟動容器，避免過早執行其他探測。 | 大型服務啟動階段。 |
| Rollout | Rollout | 部署更新逐步推進的過程。 | kubectl rollout status 檢查進度。 |
| ImagePullBackOff | ImagePullBackOff | 拉取 image 失敗後的退避重試狀態。 | 檢查 image tag、認證及網路。 |
| Pending | Pending | Pod 已接受但尚未完成容器設定或調度的階段。 | 查 Events、資源與 PVC。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Pod、Deployment、Service、ConfigMap、Secret。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Pod 是調度單位；Deployment 管理無狀態副本及 rollout；StatefulSet 提供穩定識別與儲存模板；Service 提供穩定入口。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["kubectl"]
  N1["API Server"]
  N2["Controller"]
  N3["Pod"]
  N4["Service"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

安裝 kubectl 並使用 kind/minikube 建立隔離叢集；只在已確認的 Lab context 使用後續指令。

### 操作指令／查詢範例

```bash
kubectl config current-context
kubectl create namespace handbook-lab
kubectl -n handbook-lab create deployment demo-web --image=nginx:1.28-alpine
kubectl -n handbook-lab rollout status deployment/demo-web
kubectl -n handbook-lab expose deployment demo-web --port=80
kubectl -n handbook-lab get pods,svc
kubectl -n handbook-lab port-forward svc/demo-web 8080:80
```

## 4. 怎麼知道成功？

另開終端 curl localhost:8080。確認 Service selector 與 EndpointSlice 正常。

## 5. Kubernetes／容器部署方法

此範例即 Kubernetes Lab。使用受控命名空間；kubectl delete namespace handbook-lab 會刪除其中所有資源，只能在確認測試資料後執行。

## 6. 維護、調校與排障

檢查 requests/limits、readiness/liveness/startup probe、PDB、調度、quota 及資源權限。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/tutorials/kubernetes-basics/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 進階入門實作：網路、Probe、資源、發布與驗收

```mermaid
flowchart TD
 U["curl / client"] --> S["Service selector"]
 S --> E["EndpointSlice: ready endpoints"]
 E --> P1["Pod 1"]
 E --> P2["Pod 2"]
 D["Deployment"] --> R["ReplicaSet"]
 R --> P1
 R --> P2
 N["Scheduler / kubelet"] -.-> P1
 N -.-> P2
```

Deployment 定義期望副本與發布策略；ReplicaSet 保持副本；Scheduler 選 Node；kubelet 啟動容器；Service selector 透過 EndpointSlice 找可用後端。Service 存在不代表後端 Ready，也不保證應用 DB 可用。

### 從安裝到部署

先安裝 Docker 與 [kind](https://kind.sigs.k8s.io/docs/user/quick-start/)、kubectl。使用獨立 Lab，確認本機資源及版本。

```bash
kind create cluster --name handbook
kubectl config current-context
kubectl get nodes -o wide
kubectl cluster-info
# 預期 context 為 kind-handbook；不是就停止
kubectl create namespace handbook-lab
```

使用 [完整 Web YAML](../19-labs/kubernetes-web.md)，若 namespace 已存在勿重複建立。部署後檢查 pods、svc、endpointslice。以 port-forward 及 curl 驗證 HTTP。

### 設定參數為什麼重要

| 欄位 | 用途 | 常見錯誤 |
|---|---|---|
| requests | Scheduler 資源配置基礎 | 設太低導致資源競爭 |
| limits | 資源上限（依資源類型） | CPU throttling 或 OOM |
| readinessProbe | 是否應接受一般 Service 流量 | 靜態頁無法反映必要依賴 |
| livenessProbe | 判定需重啟容器 | 過度依賴 DB 造成重啟風暴 |
| startupProbe | 啟動期保護慢啟動應用 | 設太短導致啟動失敗 |
| maxUnavailable / maxSurge | RollingUpdate 容量策略 | 無餘裕時新 Pod Pending |

### 故障演練：只在 kind-handbook

```bash
test "$(kubectl config current-context)" = kind-handbook || exit 1
kubectl -n handbook-lab create deployment broken-demo --image=nginx:handbook-nonexistent
kubectl -n handbook-lab get pods
kubectl -n handbook-lab get events --sort-by=.metadata.creationTimestamp
kubectl -n handbook-lab set image deployment/broken-demo nginx=nginx:1.28-alpine
kubectl -n handbook-lab rollout status deployment/broken-demo --timeout=180s
kubectl -n handbook-lab delete deployment broken-demo
```

等待事件後預期錯誤為 ErrImagePull/ImagePullBackOff；若網路或 registry 無法存取，修復後也可能失敗，需依事件排查。學習如何保留證據而非重啟全叢集。完成後只在確認無需保留測試資料時執行 kind delete cluster --name handbook。

官方：[Probe](https://kubernetes.io/docs/concepts/workloads/pods/probes/) · [Rolling update](https://kubernetes.io/docs/tasks/run-application/update-deployment-rolling/)。本次未建立 kind 叢集。

## 互動動畫與故障演練

### Kubernetes 流量轉發

![Kubernetes 流量轉發](../.gitbook/assets/lab-traffic.svg)

[開啟互動播放器：Kubernetes 流量轉發](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#traffic) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** Pod 1 NotReady：端點更新後，正常新流量改由 Ready Pod 2 承接；既有連線不保證無中斷。

### Kubernetes HPA 自動擴縮容

![Kubernetes HPA 自動擴縮容](../.gitbook/assets/lab-hpa.svg)

[開啟互動播放器：Kubernetes HPA 自動擴縮容](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#hpa) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** Metrics 缺失時不能按此簡式計算；檢查 metrics API、資源 requests 與 HPA conditions。
