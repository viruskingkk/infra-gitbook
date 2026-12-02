# 備份、RTO／RPO 與災難復原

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
