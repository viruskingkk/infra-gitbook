# Kubernetes 故障排查、升級與回滾

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Deployment | Deployment | 管理無狀態應用副本及滾動更新的 Kubernetes 資源。 | 兩個 Web Pod。 |
| Rollout | Rollout | 部署更新逐步推進的過程。 | kubectl rollout status 檢查進度。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Registry | Container registry | 映像倉庫；存放與分發容器 image。 | Harbor、ECR。 |
| Node | Node | Kubernetes 工作節點或叢集節點。 | 實體機或 VM。 |
| CNI | Container Network Interface | 容器網路介面規格；外掛配置 Pod 網路。 | Cilium、Calico 等。 |
| CSI | Container Storage Interface | 容器儲存介面規格。 | 讓 Kubernetes 使用雲端磁碟或其他儲存。 |
| PVC | PersistentVolumeClaim | 持久卷申請；工作負載提出的儲存需求。 | 由 StorageClass 或既有 PV 提供。 |
| PDB | Pod Disruption Budget | Pod 自願性中斷預算；限制特定驅逐操作的同時中斷量。 | 維護 drain 時保留可用副本，不防所有故障。 |
| readiness | Readiness probe | 就緒探測；判定 Pod 是否應接受一般 Service 流量。 | 啟動完成才進入後端。 |
| Drain | Node drain | 將節點工作負載有序驅逐以利維護。 | 先檢查 PDB、容量及 local storage。 |
| CrashLoopBackOff | CrashLoopBackOff | 容器反覆退出後，kubelet 延遲再次啟動的狀態。 | 先查 previous logs 與 exit code。 |
| ImagePullBackOff | ImagePullBackOff | 拉取 image 失敗後的退避重試狀態。 | 檢查 image tag、認證及網路。 |
| Pending | Pending | Pod 已接受但尚未完成容器設定或調度的階段。 | 查 Events、資源與 PVC。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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

## 互動動畫與故障演練

### Kubernetes 滾動更新與回滾

![Kubernetes 滾動更新與回滾](../.gitbook/assets/lab-rollout.svg)

[開啟互動播放器：Kubernetes 滾動更新與回滾](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#rollout) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** v2 readiness 失敗：更新停滯，檢查 Events / logs；確認資料與配置相容後人工回滾，並驗證舊版本。
