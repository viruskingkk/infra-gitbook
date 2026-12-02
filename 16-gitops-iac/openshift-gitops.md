# OpenShift GitOps：Operator 與 Argo CD

> **學習目標：** Red Hat OpenShift 整合 GitOps。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

OpenShift GitOps 是 Red Hat 整合與支援的 GitOps 方案，建立於 Argo CD，受 OpenShift 版本與 Operator channel 影響。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["OperatorHub"]
  N1["OpenShift GitOps"]
  N2["Argo CD"]
  N3["Applications"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

於支援的 OpenShift Lab，使用 OperatorHub 安裝相容 channel，核對 operator scope、預設 instance、RBAC 及 route。

### 操作指令／查詢範例

```bash
oc get csv -A
oc get argocd -A
oc get pods -n openshift-gitops
```

## 4. 怎麼知道成功？

依選定版本文件登入 route，建立測試 Application，確認 Sync/Health；若 namespace 名稱不同需替換。

## 5. Kubernetes／容器部署方法

使用 OpenShift Operator 管理，不直接混裝 upstream Argo CD 於同一 instance。檢查 SCC、OAuth、projects 與 service account。

## 6. 維護、調校與排障

依 Red Hat 支援矩陣升級，監控 reconciliation、resource tracking、repo connectivity；保留 rollback 及 Git review。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.redhat.com/en/documentation/red_hat_openshift_gitops/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
