# Helm：Chart、Values、Release 與 Rollback

> **學習目標：** Kubernetes 套件管理與參數化。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Chart 包含 templates、metadata、values；release 為叢集中的實例。values 是覆蓋設定，不能忽略 schema/版本。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Chart + Values"]
  N1["Render"]
  N2["Kubernetes Release"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方安裝 Helm CLI，下載可信 chart 固定版本並審查 values、CRD 及 image。下方以本機 chart ./demo-chart 為例。

### 操作指令／查詢範例

```bash
helm create demo-chart
helm lint ./demo-chart
helm template demo ./demo-chart -n handbook-lab
helm upgrade --install demo ./demo-chart -n handbook-lab --create-namespace --dry-run
```

## 4. 怎麼知道成功？

render 結果與期望資源相符；dry-run 不等同應用健康。正式 apply 後檢查 rollout。

## 5. Kubernetes／容器部署方法

Helm 渲染 K8s 資源；設定 environment values、secret 外部來源、namespace 與 least privilege。

## 6. 維護、調校與排障

helm history/rollback 可回復 release manifests，但不能回復 DB schema 或 PVC 資料；CRD 生命週期另行管理。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://helm.sh/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
