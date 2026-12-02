# 六大公有雲選型與共用架構

> **學習目標：** 先理解雲端資源的對應關係，而不是記憶所有產品名。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

| 類型 | AWS | GCP | Azure | Alibaba Cloud | Tencent Cloud | Huawei Cloud |
|---|---|---|---|---|---|---|
| VM | EC2 | Compute Engine | Virtual Machines | ECS | CVM | ECS |
| K8s | EKS | GKE | AKS | ACK | TKE | CCE |
| Object | S3 | Cloud Storage | Blob Storage | OSS | COS | OBS |
| Network | VPC | VPC | VNet | VPC | VPC | VPC |
| LB | ELB | Cloud Load Balancing | Load Balancer / Application Gateway | SLB | CLB | ELB |

以上是功能類別對照，不保證 API、SLA、網路及價格等價。實際服務依區域與帳戶支援。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Identity / Account"]
  N1["Region / AZ"]
  N2["VPC / Subnet"]
  N3["Compute / K8s"]
  N4["DB / Storage"]
  N5["Observability"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
  N4 --> N5
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

選一個已獲准的 sandbox，盤點 account/project、region、CIDR、IAM、預算與資源標籤。先畫網路圖及成本範圍，再建立資源。

### 操作範例

```bash
kubectl config get-contexts
# 只查詢已核准的 context，不直接切換 production
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

每一雲帳戶維持獨立權限與 Terraform state，跨雲 DNS、身分、備份及監控採共同標準。不可因使用同一工具而忽略各雲故障域與資料傳輸成本。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認 IAM 最小權限、CIDR 不重疊、可用區隔離、備份還原、費用及出口路由；記錄服務 owner。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
