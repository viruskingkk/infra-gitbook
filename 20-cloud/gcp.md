# GCP：Compute Engine、GKE、Cloud Storage 與 IAM

> **學習目標：** GCP 以 organization/folder/project 組織資源，VPC 為 global、subnet 為 regional；GKE 有 Standard 與 Autopilot 等運作模式。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

管理 VM 的 instance template、managed instance group、autoscaling 和 health check；GKE 不同模式的節點與權限控制有差異。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["IAM / Project"]
  N1["VPC"]
  N2["GCE / GKE"]
  N3["Cloud LB / Cloud SQL / GCS"]
  N4["Cloud Logging"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在授權 project 啟用必要 API、預算提醒，安裝 gcloud CLI 並登入。先確認 project，再以 sandbox 盤點 VM、GKE 與 subnet。

### 操作範例

```bash
gcloud auth list
gcloud config get-value project
gcloud compute instances list
gcloud container clusters list
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

GKE 使用 Workload Identity Federation for GKE 等受支援方式，避免將 service account key 放入 Pod。高併發時核對 autoscaling、quota、backend health、DB 與網路，而不只擴 VM。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認 VM/cluster 清冊、區域、backend health、監控、備份及計費。使用獲准測試資料，不公開 project metadata。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.cloud.google.com/sdk/docs/cheatsheet?hl=zh-tw)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
