# 故障演練：Kubernetes Pending、CrashLoop 與 Service 無回應

> **學習目標：** 不同 Pod 狀態對應不同排查層級。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Pending 先查調度、quota、PVC、taint；CrashLoop 查 exit code、previous log、probe；Service 無回應查 selector、endpoint、port、network policy。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["kubectl get"]
  N1["Events"]
  N2["Describe"]
  N3["Logs"]
  N4["EndpointSlice"]
  N5["Dependencies"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
  N4 --> N5
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

使用 [Kubernetes Web Lab](../19-labs/kubernetes-web.md)。在隔離叢集新建一個測試 Deployment，使用不存在的 image tag 模擬 image pull failure；不修改原本健康服務。

### 操作範例

```bash
kubectl -n handbook-lab get pods
kubectl -n handbook-lab get events --sort-by=.metadata.creationTimestamp
kubectl -n handbook-lab get endpointslices
kubectl -n handbook-lab describe pod <lab-pod>
# 若有前一次容器：kubectl -n handbook-lab logs <lab-pod> --previous
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

先確認 context；若 ImagePullBackOff，查 image reference、registry auth、DNS/egress；不要任意刪掉所有 Pod 或 secret。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

寫出三個可能原因與排除證據，修復測試 image 後驗證 rollout、Service、HTTP 功能。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://kubernetes.io/docs/tasks/debug/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
