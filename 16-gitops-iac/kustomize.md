# Kustomize：Base、Overlay 與 Patch

> **學習目標：** 不使用模板的 Kubernetes 配置組合。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Kustomize 以 base、overlay、patch 產生環境差異，kubectl 已整合支援。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Base resources"]
  N1["Overlay patches"]
  N2["Rendered manifests"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

建立 base Deployment/Service，overlay 修改 namespace、replicas 或 image；下方以 repo 內 overlays/stage 路徑為例。

### 操作指令／查詢範例

```bash
kubectl kustomize overlays/stage
kubectl diff -k overlays/stage
# 經核准且確認 context 後才 kubectl apply -k overlays/stage
```

## 4. 怎麼知道成功？

確認渲染 image、namespace、labels 與 selector，diff 無未預期資源。

## 5. Kubernetes／容器部署方法

與 GitOps Application path 結合；避免把原始明文 secret 放入 generator 或 repo。

## 6. 維護、調校與排障

小型 overlay 避免複製全部 YAML；針對 patch 目標、版本相容性與生成 name hash 寫檢查。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
