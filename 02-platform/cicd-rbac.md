# CI/CD、GitOps 與 Kubernetes 權責治理

## 從個人操作到共同交付

過去我在正式環境完成 Kubernetes 多環境部署、GitOps 及版本回滾，並透過維運工具降低直接 SSH／CLI 操作需求。交付平台應降低操作門檻，而非讓 Infra 成為每次部署的瓶頸。

```mermaid
graph LR
  G[Git / Review] --> CI[Build / Test / Scan]
  CI --> R[Registry / Immutable artifact]
  R --> CD[Approval / CD]
  CD --> K[Kubernetes]
  K --> V[Smoke test / Audit]
```

| 工作 | 主責建議 |
|---|---|
| 程式、測試、Image 內容、應用設定 | RD |
| 叢集、RBAC、共用模板、Runner 平台 | Infrastructure |
| 功能驗證、資安政策 | QA / Security |
| 正式發布核准 | 依既有變更權責 |

## 可部署但不授予 Cluster Admin

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployment-reader
  namespace: demo-stage
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch"]
```

範例只定義 Role，尚未建立 RoleBinding，也沒有部署寫入權。真正的 CD 身份需依資源類型、命名空間及威脅模型配置最小權限，審查可能的間接權限提升。

## Release 驗收

- 使用已驗證 artifact digest、變更核准及部署環境限定身份。
- 檢查 rollout 與業務 smoke test；失敗停止後續發布。
- 回滾前確認 schema、資料變更及舊版相容性；單純 image rollback 不等於資料回復。
- 保存版本、執行人、核准及驗證證據。
