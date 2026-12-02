# Azure：VM、VNet、AKS、Blob 與 Entra ID

> **學習目標：** Azure 資源依 tenant、subscription、resource group 與 region 管理；Entra ID 提供身分服務，Azure RBAC 控制資源權限。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Azure Load Balancer 與 Application Gateway 不同；AKS 的網路模式、private cluster 與 managed identity 依方案配置。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Entra ID"]
  N1["Subscription / RG"]
  N2["VNet"]
  N3["VM / AKS"]
  N4["Storage / Azure Monitor"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

安裝 Azure CLI，於授權 tenant 登入並指定 sandbox subscription；建立前檢查 resource group、quota、網路、資源 SKU 與成本。

### 操作範例

```bash
az account show --query '{name:name,id:id}' -o table
az group list -o table
az vm list -d -o table
az aks list -o table
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

使用 managed identity/workload identity、NSG、Azure Policy、Backup 與 Monitor。Windows VM 可用已授權的管理通道，避免公開 RDP。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

檢查 subscription、RG、VM health、AKS RBAC、磁碟加密、備份及預算。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://learn.microsoft.com/en-us/cli/azure/vm?view=azure-cli-latest)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
