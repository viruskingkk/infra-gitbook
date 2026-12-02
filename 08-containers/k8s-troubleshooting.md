# Kubernetes 故障排查、升級與回滾

> **學習目標：** 從狀態到事件、日誌及部署版本。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

CrashLoopBackOff 表示容器重複退出，Pending 可能是調度或 PVC，ImagePullBackOff 可能是 image 或 registry 權限。先讀 evidence。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Service issue"]
  N1["Events"]
  N2["Pod logs"]
  N3["Dependencies"]
  N4["Rollback"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用既有 Lab Deployment，查詢狀態、Events 與 rollout history；不直接重啟全叢集。

### 操作指令／查詢範例

```bash
kubectl -n handbook-lab get pods -o wide
kubectl -n handbook-lab get events --sort-by=.metadata.creationTimestamp
kubectl -n handbook-lab describe deployment demo-web
kubectl -n handbook-lab logs deployment/demo-web --tail=50
kubectl -n handbook-lab rollout history deployment/demo-web
```

## 4. 怎麼知道成功？

分辨 app、node、network、storage 或 dependency 異常。比對新舊版本並確認 readiness。

## 5. Kubernetes／容器部署方法

在 Lab 測試 kubectl rollout undo deployment/demo-web -n handbook-lab；只有確認 previous revision、資料相容性及授權才能在正式環境使用。

## 6. 維護、調校與排障

升級前確認 API deprecation、CNI/CSI 版本與備份；節點 drain 需依 PDB 與容量設計，不強制中斷重要服務。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/tasks/debug/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
