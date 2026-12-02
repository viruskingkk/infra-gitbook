# CI/CD、GitOps 與 Kubernetes 權責治理

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| CD | Continuous Delivery / Continuous Deployment | 持續交付／持續部署；將已驗證變更送往可發布狀態或自動上線。 | 是否需要人工核准視制度。 |
| GitOps | GitOps | 以版本控制保存期望狀態，透過控制器等方式持續調和。 | Argo CD 監看 Git 與 Kubernetes 差異。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| CI/CD | Continuous Integration / Continuous Delivery or Deployment | 持續整合及交付／部署的工程流程。 | 測試、建置、核准、發布、驗證。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Runner | Runner | 執行 CI jobs 的程式或執行環境。 | GitLab Runner、GitHub Actions runner。 |
| Artifact | Artifact | 工作產出；可保存的建置或測試結果。 | image、報告或二進位檔案。 |
| Role | Role | 依語境為 Ansible 任務組織單位或權限角色。 | Ansible role 重用配置，IAM role 控制存取。 |
| CLI | Command-Line Interface | 命令列介面。 | kubectl、aws cli。 |
| QA | Quality Assurance | 品質保證；測試與驗證流程或環境。 | 整合、回歸測試。 |
| Digest | Content digest | 內容雜湊；用來辨識特定 artifact 內容。 | sha256 比可變 tag 更適合固定版本。 |
| RBAC | Role-Based Access Control | 角色型存取控制；將權限依角色分配。 | 只允許 CI 在特定 namespace 部署。 |
| Rollout | Rollout | 部署更新逐步推進的過程。 | kubectl rollout status 檢查進度。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
