# Kubernetes 有狀態服務與儲存

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| PVC | PersistentVolumeClaim | 持久卷申請；工作負載提出的儲存需求。 | 由 StorageClass 或既有 PV 提供。 |
| StatefulSet | StatefulSet | 提供穩定 Pod 識別、順序等能力的控制器。 | 資料庫部署仍需產品自己的複寫。 |
| Operator | Kubernetes Operator | 以控制器封裝應用維運知識的部署模式。 | 自動管理 DB 拓撲，仍需驗收。 |
| Pod | Pod | Kubernetes 最小調度單位，可含一個或多個容器。 | 同 Pod 容器共享網路 namespace。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| StorageClass | StorageClass | 定義儲存供應方式及參數的資源。 | 指定 CSI provisioner。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** PVC、StatefulSet、Operator、備份。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

StatefulSet 不會自動提供資料庫 replication 或 failover。Operator 根據產品知識管理拓撲，但仍需驗證。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["StorageClass"]
  N1["PVC"]
  N2["StatefulSet"]
  N3["Database"]
  N4["Backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

確認 StorageClass、PVC access mode、reclaim policy、區域與備份支援。先用單節點無業務資料 Lab。

### 操作指令／查詢範例

```bash
kubectl get storageclass
kubectl -n handbook-lab get pvc
kubectl -n handbook-lab get statefulsets
kubectl -n handbook-lab get pods -o wide
```

## 4. 怎麼知道成功？

PVC Bound、資料在測試 Pod 重建後仍存在、業務驗證正常。

## 5. Kubernetes／容器部署方法

選用產品官方 Operator 或維護中的 chart；設定持久化、secret、resources、服務和 topology。資料庫 PVC 不應直接共享給多個獨立 writer。

## 6. 維護、調校與排障

驗證備份還原、storage latency、空間、quorum、升級相容性。刪除 StatefulSet/PVC 前先確認資料保留政策。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
