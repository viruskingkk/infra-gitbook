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
