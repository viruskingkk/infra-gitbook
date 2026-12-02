# AWS：EC2、VPC、EKS、S3 與 IAM

> **學習目標：** AWS 資源以帳戶、region 與 AZ 組織。EC2/EBS 提供運算及區塊儲存，S3 為物件儲存，EKS 提供託管 Kubernetes 控制平面。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

先辨識 public/private subnet 的 route、Internet Gateway 與 NAT 角色；Security Group 為有狀態規則，NACL 為無狀態。Pod 身分與 node 身分應分離。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["IAM"]
  N1["VPC / Subnet"]
  N2["EC2 / EKS"]
  N3["ALB / RDS / S3"]
  N4["CloudWatch"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在授權 sandbox 安裝 AWS CLI v2，使用 SSO 或短效身份登入，核對 region；以 console 或 Terraform plan 審查 EC2/EKS、VPC、SG、EBS、S3 與費用後才建立。

### 操作範例

```bash
aws sts get-caller-identity
aws configure list
aws ec2 describe-instances --region ap-southeast-1 --query 'Reservations[].Instances[].InstanceId'
aws eks list-clusters --region ap-southeast-1
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

EKS 排障先比對控制平面權限、node role、CNI IP、CoreDNS、CSI、LB health 和 Pod identity。避免公開 API endpoint 或 bucket；依實際需求限制。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認正確帳戶、region、叢集存取、跨 AZ 容量、備份及成本；讀取的帳戶資訊不得公開。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.aws.amazon.com/cli/latest/reference/eks/list-clusters.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
