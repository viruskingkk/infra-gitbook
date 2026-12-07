# Albert's Infrastructure Engineering Handbook

企業基礎架構、DevOps、SRE、OPS 與 Platform Engineering 實戰知識庫

我是周家駿（Albert），具備 13–14 年 IT 實務、7 年以上 DevOps／SRE 及約 10 年正式人員管理經驗。從實體機房、虛擬化、Linux、網路、雲端及容器，到資料庫、中介件、自動化、監控、資安及團隊治理，希望將實際工程經驗轉化為可以重複使用的技術知識。

## 互動式技術實驗室（NEW）

[10 個動畫課程與異常演練](31-interactive-labs/README.md) · [開啟互動播放器](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/)

支援逐步解說、自動播放、速度調整、瀏覽器中文朗讀、故障情境與自我驗收。原有知識庫文章保留，動畫為教學示意，不會連接真實主機。

## 從零開始的學習路線

```mermaid
flowchart LR
  A["新人：Linux / Network / Git"] --> B["Docker / Compose"]
  B --> C["Database / MQ / Proxy"]
  C --> D["Kubernetes / CI-CD / IaC"]
  D --> E["Monitoring / Logging / SRE"]
  E --> F["Security / HA / DR / Governance"]

```

目前收錄 **170 篇技術文章、Lab 與名詞索引**，原有實務案例保留，新增多雲、Windows、自動化、網路、HA 與進階演練。

| 我想學習 | 從這裡開始 |
| --- | --- |
| 完全沒有經驗 | [新人學習地圖](07-learning/roadmap.md) |
| 環境與維運流程 | [環境生命週期](07-learning/environment-lifecycle.md)、[OPS Runbook](07-learning/ops-runbook.md) |
| Docker / Kubernetes | [Docker](08-containers/docker.md)、[Kubernetes](08-containers/kubernetes.md)、[完整 K8s Lab](19-labs/kubernetes-web.md) |
| SQL / NoSQL | [資料庫選型](09-databases/selection.md)、[Redis](10-nosql/redis.md) |
| MQ | [MQ 選型](11-messaging/selection.md) |
| 日誌、監控 | [Logging 架構](12-logging/architecture.md)、[監控整合 Lab](19-labs/monitoring.md) |
| Proxy / LB | [Nginx](14-network/nginx.md)、[HAProxy](14-network/haproxy.md)、[AWS ELB](14-network/aws-elb.md) |
| Azure DevOps 企業交付 | [ADO 入門](30-azure-devops/overview.md)、[Classic / YAML Pipeline](30-azure-devops/pipelines.md)、[離線建置](30-azure-devops/offline-build.md) |
| CI/CD / GitOps / IaC | [Git](15-git-ci/git.md)、[Argo CD](16-gitops-iac/argocd.md)、[實作 Lab](19-labs/ci-iac.md) |
| 安全與治理 | [IAM](17-security/iam.md)、[資安事故](17-security/incident-security.md) |
| 六大雲端與混合雲 | [多雲選型](20-cloud/multi-cloud.md)、[混合雲專線](20-cloud/hybrid-network.md)、[FinOps](20-cloud/finops.md) |
| Windows Server 與企業 IT | [Windows 維運](21-windows/windows-basics.md)、[AD / DNS / GPO](21-windows/ad-dns.md) |
| Shell / PowerShell / Python | [Bash](22-scripting/bash.md)、[PowerShell](22-scripting/powershell.md)、[Python](22-scripting/python.md) |
| 網路設備與機房治理 | [設備配置管理](23-network-ops/network-device-management.md)、[機房與 Storage](23-network-ops/datacenter-storage.md) |
| DB / MQ Production HA | [PostgreSQL HA](24-data-ha/postgresql-ha.md)、[Kafka HA](25-mq-ha/kafka-ha.md)、[訊息可靠性](25-mq-ha/delivery-semantics.md) |
| 新人實戰與故障演練 | [30 天學習清單](26-practice/learning-checklist.md)、[DR 演練](26-practice/disaster-recovery-drill.md) |
| HA 與備份實作 | [PostgreSQL 主從](27-ha-labs/postgresql-replication.md)、[Redis 主從](27-ha-labs/redis-replication.md)、[備份還原](27-ha-labs/postgresql-restore.md) |
| 集群與大規模主機治理 | [集群管理入門](29-cluster-management/fundamentals.md)、[主機群治理](29-cluster-management/fleet.md)、[多集群管理](29-cluster-management/multi-cluster.md)、[實作 Lab](29-cluster-management/lab.md) |
| 實際工程成果 | [個人工程實績與作品集](06-portfolio/engineering-cases.md) |

## 專業名詞快速查詢

[IT 技術專業名詞索引](28-glossary/README.md) 收錄 417 個詞條，提供英文名稱、中文白話解釋及實際情境。各篇另有相關名詞註解，保留英文原文以便閱讀官方文件。

## 如何閱讀每一篇

先看用途與架構圖，再做隔離 Lab、觀察驗收結果，最後了解 Production 調校、權限、備份及排障。產品版本、安裝路徑及環境不同時，請以官方文件及實際測試為準。

- 個人實績、通用教學、假設架構分開呈現；未主張所有工具均為本人已完成的正式環境案例。
- 可複製配置及指令為學習範例，非本次實機驗證結果。複雜分散式產品及託管服務提供產品適用的安裝途徑，而非虛構通用 Compose 或 Kubernetes YAML。
- 不含企業內部位址、客戶資料、憑證或未公開架構。正式環境操作須依權限與變更制度。

[個人技術作品集](https://viruskingkk.github.io/resume/) · [GitHub](https://github.com/viruskingkk)

