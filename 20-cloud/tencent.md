# 騰訊雲：CVM、VPC、TKE、COS 與 CAM

> **學習目標：** Tencent Cloud CVM 為雲主機、TKE 為容器平台、COS 為物件儲存、CAM 管理身份與權限。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

CLB、SG、路由與容器網路需一起驗證；CVM 與 TKE 的故障域及 node pool 資源不可只用容器數判斷。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["CAM"]
  N1["VPC / Subnet"]
  N2["CVM / TKE"]
  N3["CLB / DB / COS"]
  N4["CLS"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

依官方安裝 TCCLI，使用已核准 profile，確認 region。先讀取 CVM 清冊，不執行建立或刪除。

### 操作範例

```bash
tccli --version
tccli cvm DescribeInstances --region ap-guangzhou
# region 依實際 sandbox 更換
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

TKE 依支援模式配置 Kubernetes RBAC、CAM role、CNI、CBS/CSI、CLB、CLS；管理 COS policy、版本與生命週期。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認 CVM、TKE、CLB backend 健康、權限、容量、備份及費用；公開教學只用虛構 ID。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www-sg.tencentcloud.com/document/product/1013/52425)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
