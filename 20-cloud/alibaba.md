# 阿里雲：ECS、VPC、ACK、OSS 與 RAM

> **學習目標：** Alibaba Cloud 的 ECS 提供 VM、ACK 提供容器叢集、OSS 提供物件儲存，RAM 為身份及權限管理。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

VPC 與 vSwitch 需規劃 region/zone；SLB 產品家族不同模式需核對 listener、健康檢查及網路。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["RAM"]
  N1["VPC / vSwitch"]
  N2["ECS / ACK"]
  N3["SLB / RDS / OSS"]
  N4["SLS / CloudMonitor"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

從官方安裝 Alibaba Cloud CLI，採已核准的 RAM role/STS profile，確認 region 與 profile。使用 console/CLI 先讀取 ECS 清冊。

### 操作範例

```bash
aliyun version
aliyun ecs DescribeInstances --RegionId cn-hangzhou --region cn-hangzhou
# region 需換成自己的授權 sandbox
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

ACK 依實際模式管理 node pool、Terway/其他支援網路、CSI、SLB 與 workload identity；OSS 設私有 bucket、保留與加密。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

檢查 RAM policy、ECS/ACK 清冊、vSwitch IP、SLB target health、監控與備份。不同站點可能有合規或服務差異。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.alibabacloud.com/help/en/ecs/developer-reference/create-and-manage-an-ecs-instance-by-using-cli-commands/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
