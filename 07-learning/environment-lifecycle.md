# DEV / QA / Stage / UAT / PROD 環境與發布流程

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| PROD | Production | 正式營運環境。 | 真實客戶與資料，受控發布。 |
| DEV | Development | 開發環境。 | 使用合成資料驗證功能。 |
| QA | Quality Assurance | 品質保證；測試與驗證流程或環境。 | 整合、回歸測試。 |
| Stage | Staging | 預備或整合驗證環境；定義依組織。 | 驗證 artifact 與設定。 |
| UAT | User Acceptance Testing | 使用者驗收測試。 | 業務確認核心情境。 |
| Rollback | Rollback | 回滾；將版本或配置回到已知可用狀態。 | 應用回滾不等於資料庫回復。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| Pipeline | Pipeline | 工作流水線；依條件執行一系列任務。 | GitLab validate→deploy。 |
| Artifact | Artifact | 工作產出；可保存的建置或測試結果。 | image、報告或二進位檔案。 |
| Overlay | Kustomize overlay | 覆蓋層；在共用 base 上套用環境差異。 | overlays/prod。 |
| Infra | Infrastructure | 基礎架構；提供運算、網路、儲存等服務底座。 | 例如管理 VM、機房與雲端資源。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| Commit | Commit | 版本控制中的變更快照紀錄。 | 可追蹤某次配置更新。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| GitOps | GitOps | 以版本控制保存期望狀態，透過控制器等方式持續調和。 | Argo CD 監看 Git 與 Kubernetes 差異。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 環境隔離、版本提升、核准及回滾。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

DEV 快速驗證；QA/Stage 整合測試；UAT 業務驗收；PROD 正式營運。組織可能合併部分環境，不能把名稱當作固定制度。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["DEV"]
  N1["QA / Stage"]
  N2["UAT"]
  N3["PROD"]
  N4["Verify"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

以 Git 建立 base 與各環境 overlay；定義 owner、資料分類、環境網路、憑證來源與批准人。建置一次 immutable artifact，經驗證後以 digest 提升版本。

### 操作指令／查詢範例

```bash
kubectl config current-context
kubectl get deploy -n demo-stage
kubectl rollout status deployment/demo-web -n demo-stage --timeout=120s
```

## 4. 怎麼知道成功？

核對 image digest、配置差異、功能測試、資料遷移相容性及回滾條件。

## 5. Kubernetes／容器部署方法

以 namespace、RBAC、NetworkPolicy、Quota 或獨立叢集隔離；Prod 使用受控 Pipeline 身份，非個人長期 cluster-admin。

## 6. 維護、調校與排障

保留發布證據與事故紀錄。緊急修補仍須記錄核准；資料庫不可逆變更需獨立回復策略。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/concepts/security/multi-tenancy/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 實戰：從 DEV 到 PROD 的完整發布契約

假設訂單服務 web-api 已產出 image digest。DEV 可以快速迭代，Stage 進行整合測試，UAT 由業務驗收，PROD 僅由核准的交付身份部署。不同組織可合併 QA/Stage，不應硬套名稱。

| 環境 | 資料 | 權限 | 主要 Gate |
|---|---|---|---|
| DEV | 合成資料 | RD 可操作授權資源 | 單元測試、lint |
| QA/Stage | 去識別測試資料 | QA / CI 執行測試 | Integration、Scan |
| UAT | 核准驗收資料 | 業務驗收、受控部署 | Acceptance、回歸 |
| PROD | 真實資料 | 最小權限 pipeline/運維 | Change approval、Smoke、監控 |

```mermaid
flowchart LR
 C["Commit"] --> B["Build once / scan"]
 B --> S["Stage: digest"]
 S --> U["UAT: same digest"]
 U --> A["Production approval"]
 A --> P["Canary / rollout"]
 P --> V{"Business smoke OK?"}
 V -->|Yes| D["Record release"]
 V -->|No| R["Stop and evaluate rollback"]
```

### Repo 及配置設計

```text
app-repo/
  src/
  tests/
  Dockerfile
infra-repo/
  base/
  overlays/dev/
  overlays/stage/
  overlays/uat/
  overlays/prod/
  release-records/
```

同一 artifact digest 不代表配置完全相同。環境差異應由 overlay、secret reference、DB endpoint、resource quota 與網路規則管理；不能把 PROD 憑證複製到 DEV。產出版本清單包含 commit、image digest、config revision、DB migration、批准與測試結果。

### 真正的回滾決策

| 變更類型 | 可能回復方式 | 不能忽略 |
|---|---|---|
| Image / config | Revert Git 或既有 Deployment revision | 相依版本與資料 schema |
| DB migration | 相容的 forward fix 或核准還原 | 已寫入新資料可能不能安全降版 |
| Infra | 審核反向 plan | 資源重建可能毀損資料 |
| DNS/LB | 回切流量 | TTL、舊站容量、資料 writer |

```bash
kubectl config current-context
kubectl -n handbook-lab get deployment demo-web -o jsonpath='{.spec.template.spec.containers[*].image}'
kubectl -n handbook-lab rollout history deployment/demo-web
kubectl -n handbook-lab rollout status deployment/demo-web --timeout=120s
```

僅在既有 [K8s Lab](../19-labs/kubernetes-web.md) 執行。完成發布後保存 HTTP、交易、日誌及 error rate，而不只看 rollout status。GitOps 若管理此 Deployment，應透過 Git revert 避免 controller 覆蓋手動變更。

**練習：** 模擬一個新版本 readiness failure，寫出 GO/NO-GO、停損條件與核准人；不使用真實 PROD 帳號。交付一份 release record 及回切演練紀錄。
