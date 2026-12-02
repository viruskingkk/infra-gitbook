# 備份、RTO／RPO 與災難復原

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| RTO | Recovery Time Objective | 復原時間目標；服務允許中斷多久。 | 例如希望 15 分鐘內恢復，並非實測結果。 |
| RPO | Recovery Point Objective | 復原點目標；可接受回復點與故障時間的差距。 | 5 分鐘 RPO 代表可接受至多約 5 分鐘的資料遺失窗口。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| PV | PersistentVolume | 持久卷；叢集的儲存資源。 | 可對應實體或雲端磁碟。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


## 備份成功不等於復原成功

備份應涵蓋應用配置、資料庫、VM 或持久化儲存、憑證及必要依賴。Kubernetes YAML 匯出不包含 PV 資料，也不代表完成叢集或應用災難復原。

| 概念 | 定義 |
|---|---|
| RTO | 可接受的服務復原時間目標 |
| RPO | 可接受的資料損失時間目標 |
| Restore test | 從備份實際還原並驗證 |

## Kubernetes 唯讀清冊示範

```bash
kubectl config current-context
kubectl get namespaces
kubectl get deployments,statefulsets,daemonsets -n demo-stage
kubectl get pvc -n demo-stage
```

正式備份方案需針對 Secret、PV、外部 DB 與叢集配置選擇對應工具。不要把含 Secret 的 manifests 放在公開 repo；Base64 不是加密。

## Recovery Kit 驗收

- 清冊列出範圍、版本、備份時間、所有者及依賴。
- 備份加密、限制存取，另存至獨立故障域。
- 完整性檢查（例如 SHA-256）驗證檔案未損毀，但不能代替應用還原測試。
- 在隔離環境還原、驗證資料與功能，再記錄實測 RTO/RPO。

我曾建立 Kubernetes Recovery Kit 與備份清冊／雜湊驗證流程；完整復原是否成功仍以實際演練結果為準。
