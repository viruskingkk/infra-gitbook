# 華為雲：ECS、CCE、EVS、OBS 與 IAM

> **學習目標：** Huawei Cloud 以 IAM、project、region 管理資源；ECS/EVS 提供主機與磁碟，CCE 為容器服務，OBS 為物件儲存。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

CCE 的網路、node pool 與儲存類型依叢集規格而異。IAM 資源權限與 Kubernetes RBAC 都需要檢查。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["IAM / Project"]
  N1["VPC"]
  N2["ECS / CCE"]
  N3["ELB / RDS / OBS"]
  N4["Cloud Eye / LTS"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

登入已核准 sandbox 的 Huawei Cloud Console，進入 ECS / CCE 清冊。API Explorer 可依實際 region/project 產生簽署請求，避免自行拼接簽名或在文件放 AK/SK。

### 操作範例

```bash
kubectl config current-context
kubectl get nodes -o wide
# 使用 CCE console 下載的受控 kubeconfig；不要輸出 kubeconfig 內容
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

以官方 CCE API 的 List Clusters/List Nodes 查詢資源；設定 EVS/OBS 備份、ELB 健康檢查、LTS 與 Cloud Eye 告警。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

核對 project ID、region、node pool、CNI/CSI、ELB、IAM 與備份。不要把 kubeconfig 或 API 憑證提交 Git。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://support.huaweicloud.com/intl/en-us/api-cce/cce_02_0239.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
