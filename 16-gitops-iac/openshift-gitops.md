# OpenShift GitOps：Operator 與 Argo CD

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| GitOps | GitOps | 以版本控制保存期望狀態，透過控制器等方式持續調和。 | Argo CD 監看 Git 與 Kubernetes 差異。 |
| Operator | Kubernetes Operator | 以控制器封裝應用維運知識的部署模式。 | 自動管理 DB 拓撲，仍需驗收。 |
| CD | Continuous Delivery / Continuous Deployment | 持續交付／持續部署；將已驗證變更送往可發布狀態或自動上線。 | 是否需要人工核准視制度。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| OAuth | OAuth 2.0 | 授權框架；讓應用取得受限資源存取權。 | 本身不是完整身分驗證協定。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |
| RBAC | Role-Based Access Control | 角色型存取控制；將權限依角色分配。 | 只允許 CI 在特定 namespace 部署。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Red Hat OpenShift 整合 GitOps。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

OpenShift GitOps 是 Red Hat 整合與支援的 GitOps 方案，建立於 Argo CD，受 OpenShift 版本與 Operator channel 影響。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["OperatorHub"]
  N1["OpenShift GitOps"]
  N2["Argo CD"]
  N3["Applications"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

於支援的 OpenShift Lab，使用 OperatorHub 安裝相容 channel，核對 operator scope、預設 instance、RBAC 及 route。

### 操作指令／查詢範例

```bash
oc get csv -A
oc get argocd -A
oc get pods -n openshift-gitops
```

## 4. 怎麼知道成功？

依選定版本文件登入 route，建立測試 Application，確認 Sync/Health；若 namespace 名稱不同需替換。

## 5. Kubernetes／容器部署方法

使用 OpenShift Operator 管理，不直接混裝 upstream Argo CD 於同一 instance。檢查 SCC、OAuth、projects 與 service account。

## 6. 維護、調校與排障

依 Red Hat 支援矩陣升級，監控 reconciliation、resource tracking、repo connectivity；保留 rollback 及 Git review。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.redhat.com/en/documentation/red_hat_openshift_gitops/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
