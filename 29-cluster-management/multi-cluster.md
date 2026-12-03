# 多集群管理：Rancher、GitOps、地端與六大公有雲

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 術語
| 名詞 | 中文 | 意義 |
|---|---|---|
| Management plane | 管理平面 | 集中策略、身份、清冊、治理 |
| Downstream cluster | 下游叢集 | 被管理、實際承載 workload 的叢集 |
| GitOps | Git 驅動的宣告式營運 | 以 Git 期望狀態持續協調 |
| Drift | 配置漂移 | 實際狀態與期望配置不一致 |
| RBAC | Role-Based Access Control | 依角色授權 |
| OIDC | OpenID Connect | 身分驗證協定 |
| Tenant | 租戶 | 隔離的使用者或業務權責範圍 |
| SSO | Single Sign-On | 單一登入 |

## 2. 集中管理設計
```mermaid
flowchart TD
  G["Git / review / approved manifests"] --> O["Argo CD / delivery controller"]
  I["SSO / RBAC / audit"] --> M["Rancher or approved management plane"]
  M --> A["On-prem Kubernetes"]
  M --> B["Cloud cluster A"]
  M --> C["Cloud cluster B"]
  O --> A
  O --> B
  O --> C
  A -.-> T["Central telemetry"]
  B -.-> T
  C -.-> T
```

| 工具 | 責任 | 不等於 |
|---|---|---|
| Rancher | 多 K8s 集群管理、存取與部分生命週期能力（依類型） | 任意雲端控制平面均可完整管理 |
| Argo CD | 應用宣告式部署與 drift 協調 | 所有 OS patch 或物理設備管理 |
| Terraform | 基礎設施配置與變更 | 所有 workload 的持續控制 |
| AWX | 主機／設備配置與受控任務 | Kubernetes scheduler |
| Prometheus / Logging | 集中觀測 | 部署與修改權限 |

同一物件明確 ownership，Terraform、GitOps、人工操作不互相覆寫。以集群為隔離邊界，區分 Dev/Stage/UAT/Prod、敏感租戶及故障域。Namespace 不是對所有威脅情境都足夠的安全隔離。

## 3. 集群註冊流程
先建立專用管理平面及 TLS、備份、身份、DNS、網路出口；依 Rancher 版本與目標 cluster 類型確認支援能力、註冊所需權限、agent 連線與相容性。核准匯入指令需先閱讀與審查，只在核對 context 的目標 Lab 執行。匯入通常會建立高權限元件，不能盲貼遠端 kubectl 指令。註冊後確認 cluster、nodes、agent、RBAC、audit、斷線行為與移除流程；正式管理叢集失效時保留受控 break-glass（緊急存取）路徑。

## 4. 跨雲內網與集群清冊
地端與公有雲透過專線／VPN、Private DNS、核准私有 API 管理通道連接；不應為集中管理而將 API、etcd、DB 或管理 UI 對 Internet 全開。核對 CIDR、路由回程、TLS、代理及 egress。詳見 [混合雲專線](../20-cloud/hybrid-network.md)。可用 CSV 記錄 cluster-id、provider、region、env、version、owner、failure-domain、API access、backup policy、SLO、maintenance window，真實 endpoint 內部保存。

```bash
kubectl config get-contexts
# 使用獲准、明確指定的測試 context
kubectl --context kind-handbook-cluster get nodes
kubectl --context kind-handbook-cluster auth can-i get pods -A
```

不要把個人完整 kubeconfig 集中上傳或複製到所有 runner。每個集群獨立身份、短效憑證及授權，部署 Prod 另行核准。

## 5. 大規模集群升級波次
先管理平面相容性 → Lab → Dev → Stage → UAT → 單一低風險 Prod 集群 → 其餘 Prod 按地區與業務批次。每個集群獨立確認 API、Node、CNI/CSI、GitOps、業務 SLO、備份及故障後容量。禁止一次同步破壞所有地區。管理 agent disconnect 不等於 workload 全部 down，要從授權直接管理通道確認。參考：[Rancher registering clusters](https://ranchermanager.docs.rancher.com/how-to-guides/new-user-guides/kubernetes-clusters-in-rancher-setup/register-existing-clusters)、[Argo CD](../16-gitops-iac/argocd.md)。
