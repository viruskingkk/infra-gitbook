# Kubernetes 基礎與 kubectl 操作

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
