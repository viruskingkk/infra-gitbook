# Argo CD：Application、Sync、Health 與 Drift

> **學習目標：** 宣告式 Kubernetes 持續交付。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Argo CD 持續比較 Git 期望狀態與叢集狀態。OutOfSync 是差異，Degraded 是健康異常，兩者不同。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Git desired state"]
  N1["Argo CD"]
  N2["K8s live state"]
  N3["Health / Drift"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用 Lab K8s，從官方 release 安裝固定版本 manifest/Helm，建立 argocd namespace，檢查 controller/server/repo-server。

### 操作指令／查詢範例

```bash
kubectl get pods -n argocd
kubectl -n argocd get applications
kubectl -n argocd port-forward svc/argocd-server 8080:443
```

## 4. 怎麼知道成功？

以官方流程取得初始密碼並改密碼；建立指向測試 Git repo 的 Application，先手動 Sync。

## 5. Kubernetes／容器部署方法

Argo CD 本身部署在 K8s；設定 AppProject、destination、repo credentials、RBAC、TLS，避免所有 app 任意操作所有叢集。

## 6. 維護、調校與排障

自動 sync/prune/selfHeal 需按環境風險配置；回滾通常應 revert Git，避免 GitOps 再覆蓋手動回滾。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://argo-cd.readthedocs.io/en/stable/getting_started/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
