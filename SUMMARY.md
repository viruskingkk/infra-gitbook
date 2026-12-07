# Table of contents

* [首頁](README.md)
* [IT 技術專業名詞索引](28-glossary/README.md)

## 01｜基礎架構

* [Linux 主機故障排查：從症狀到證據](01-foundations/linux-diagnostics.md)
* [網路排查、HA 與 Load Balancing](01-foundations/network-ha-lb.md)
* [Proxmox、VMware 與儲存備援](01-foundations/virtualization-storage.md)

## 02｜平台工程

* [地端 Kubernetes：從 Proxmox 到平台治理](02-platform/kubernetes-onprem.md)
* [CI/CD、GitOps 與 Kubernetes 權責治理](02-platform/cicd-rbac.md)
* [Terraform 自助式建置與 IaC](02-platform/terraform-self-service.md)

## 03｜維運自動化

* [AWX 千台主機治理與批次安全](03-automation/awx-fleet.md)
* [OPS HUB：自助式維運平台的設計原則](03-automation/operations-portal.md)

## 04｜SRE 與可靠性

* [Prometheus、Grafana 與集中式 Logging](04-reliability/observability.md)
* [Production Incident 與 AI 輔助排障](04-reliability/incident-response.md)
* [備份、RTO／RPO 與災難復原](04-reliability/backup-dr.md)

## 05｜企業治理

* [跨機房遷移與流量切換 Runbook](05-enterprise/idc-migration.md)
* [資料庫主從同步與支付系統可靠性](05-enterprise/database-payment.md)
* [資安維運：最小權限、攻擊防禦與事件處理](05-enterprise/security-governance.md)
* [高併發、容量規劃與雲端成本](05-enterprise/capacity-cost.md)
* [7×24 團隊、知識傳承與技術治理](05-enterprise/team-knowledge.md)

## 06｜實績與作品集

* [我的工程實績與作品集索引](06-portfolio/engineering-cases.md)

## 07｜新人學習與環境管理

* [新人學習地圖：DevOps、SRE、OPS、Infra](07-learning/roadmap.md)
* [DEV / QA / Stage / UAT / PROD 環境與發布流程](07-learning/environment-lifecycle.md)
* [OPS 日常、值班、交接與變更管理](07-learning/ops-runbook.md)
* [SRE：SLI、SLO、SLA、Error Budget](07-learning/sre-foundations.md)
* [DevOps：從需求到可回滾的交付](07-learning/devops-foundations.md)
* [Infra：實體、虛擬化、網路及儲存基礎](07-learning/infra-foundations.md)

## 08｜Docker 與 Kubernetes 操作

* [Docker 基礎、Image、Container、Volume](08-containers/docker.md)
* [Docker Compose 多服務環境](08-containers/compose.md)
* [Kubernetes 基礎與 kubectl 操作](08-containers/kubernetes.md)
* [Kubernetes 故障排查、升級與回滾](08-containers/k8s-troubleshooting.md)
* [Kubernetes 有狀態服務與儲存](08-containers/k8s-stateful.md)

## 09｜SQL 與分析型資料庫

* [資料庫選型：OLTP、OLAP、Replication](09-databases/selection.md)
* [PostgreSQL：安裝、SQL、備份與調校](09-databases/postgresql.md)
* [MySQL：InnoDB、SQL、Replication 與維護](09-databases/mysql.md)
* [TiDB：分散式 SQL、TiKV、PD 與 TiCDC](09-databases/tidb.md)
* [ClickHouse：列式 OLAP、MergeTree 與日誌分析](09-databases/clickhouse.md)
* [SQLite：嵌入式資料庫與 WAL](09-databases/sqlite.md)
* [Apache Doris：FE、BE、OLAP 與日誌](09-databases/doris.md)

## 10｜NoSQL、Cache 與 Key-Value

* [Redis：Cache、TTL、Persistence 與 HA](10-nosql/redis.md)
* [Valkey：開源 Key-Value、Cache 與維護](10-nosql/valkey.md)
* [MongoDB：Document、索引、Replica Set 與備份](10-nosql/mongodb.md)

## 11｜MQ 與事件串流

* [MQ 選型：Queue、Topic、Event Streaming](11-messaging/selection.md)
* [RabbitMQ：Exchange、Queue、Binding 與 ACK](11-messaging/rabbitmq.md)
* [Apache ActiveMQ：Classic 與 Artemis](11-messaging/activemq.md)
* [Apache Kafka：Topic、Partition、Consumer Group 與 KRaft](11-messaging/kafka.md)
* [Apache Pulsar：Broker、BookKeeper、Topic 與 Subscription](11-messaging/pulsar.md)
* [Apache RocketMQ：NameServer、Broker、Proxy 與 Consumer](11-messaging/rocketmq.md)
* [NATS 與 JetStream：輕量 Pub/Sub 及持久訊息](11-messaging/nats.md)

## 12｜集中式日誌與分析

* [Logging 架構、欄位、保留與選型](12-logging/architecture.md)
* [ELK / Elastic Stack：Elasticsearch、Logstash、Kibana](12-logging/elastic.md)
* [OpenSearch 與 Dashboards](12-logging/opensearch.md)
* [Grafana Loki：LogQL、Label 與物件儲存](12-logging/loki.md)
* [ClickHouse / Apache Doris 日誌分析](12-logging/sql-logs.md)
* [AWS CloudWatch Logs：Log Group、Insights 與保留](12-logging/cloudwatch.md)
* [Google Cloud Logging：Log Router 與 Logs Explorer](12-logging/gcp-logging.md)
* [Azure Monitor Logs：Workspace、KQL 與 DCR](12-logging/azure-monitor.md)
* [Graylog：Input、Stream、Pipeline 與 Index Set](12-logging/graylog.md)

## 13｜監控、告警與可觀測性

* [Prometheus：Metrics、PromQL 與 Alert Rules](13-monitoring/prometheus.md)
* [Grafana：Dashboard、Datasource 與告警](13-monitoring/grafana.md)
* [Alertmanager：分組、路由、抑制與通知](13-monitoring/alertmanager.md)
* [Zabbix：Agent、Server、Proxy、Trigger](13-monitoring/zabbix.md)

## 14｜Proxy、Load Balancer 與 CDN

* [AWS ELB / ALB / NLB：選型、Target Group 與 HA](14-network/aws-elb.md)
* [Nginx：反向代理、TLS、WebSocket 與日誌](14-network/nginx.md)
* [HAProxy：TCP/HTTP LB、Health Check 與切換](14-network/haproxy.md)
* [CDN、WAF、Origin 與流量保護](14-network/cdn-waf.md)

## 15｜Git 與 CI/CD Pipeline

* [Git 基礎：分支、Commit、Merge、Review](15-git-ci/git.md)
* [GitHub 與 GitHub Actions：CI、Artifacts、環境](15-git-ci/github-actions.md)
* [GitLab：Repo、Merge Request、Registry 與 Runner](15-git-ci/gitlab.md)
* [GitLab CI：Stages、Rules、Runner 與部署](15-git-ci/gitlab-ci.md)
* [Gitea：輕量 Git Server、Actions 與備份](15-git-ci/gitea.md)
* [Drone CI：Pipeline、Runner 與 Git 整合](15-git-ci/drone.md)
* [Jenkins：Controller、Agent、Jenkinsfile 與 AWX](15-git-ci/jenkins.md)

## 16｜GitOps、IaC 與自動化工具

* [Argo CD：Application、Sync、Health 與 Drift](16-gitops-iac/argocd.md)
* [OpenShift GitOps：Operator 與 Argo CD](16-gitops-iac/openshift-gitops.md)
* [Helm：Chart、Values、Release 與 Rollback](16-gitops-iac/helm.md)
* [Kustomize：Base、Overlay 與 Patch](16-gitops-iac/kustomize.md)
* [Terraform：Provider、State、Plan、Apply](16-gitops-iac/terraform.md)
* [Ansible：Inventory、Playbook、Role 與冪等](16-gitops-iac/ansible.md)
* [AWX：Operator、Inventory、Credentials 與 Job Template](16-gitops-iac/awx.md)

## 17｜資安、身分與治理

* [IAM、RBAC、Secret 與憑證治理](17-security/iam.md)
* [Linux、Docker、Kubernetes 安全基線](17-security/hardening.md)
* [資安事故、WAF 與異常流量應變](17-security/incident-security.md)

## 18｜開源維運與資料治理工具

* [Flyway：Database Migration、版本與 Schema History](18-tools/flyway.md)
* [JumpServer：堡壘機、資產與稽核](18-tools/jumpserver.md)
* [Redis Insight：GUI 查詢與安全操作](18-tools/redis-insight.md)
* [Yearning：SQL 審核、工單與受控變更](18-tools/yearning.md)

## 19｜可複製實作 Lab

* [PostgreSQL Compose Lab](19-labs/postgresql.md)
* [MySQL Compose Lab](19-labs/mysql.md)
* [ClickHouse Compose Lab](19-labs/clickhouse.md)
* [Redis Compose Lab](19-labs/redis.md)
* [Valkey Compose Lab](19-labs/valkey.md)
* [MongoDB Compose Lab](19-labs/mongodb.md)
* [RabbitMQ Compose Lab](19-labs/rabbitmq.md)
* [Prometheus、Grafana、Alertmanager 整合 Lab](19-labs/monitoring.md)
* [Nginx Reverse Proxy Compose Lab](19-labs/nginx.md)
* [HAProxy 雙後端 Compose Lab](19-labs/haproxy.md)
* [GitHub Actions、GitLab CI、Drone、Jenkins、Terraform、Ansible 實作](19-labs/ci-iac.md)
* [Kubernetes Deployment、Service、ConfigMap 完整 Lab](19-labs/kubernetes-web.md)
* [基礎架構維運手冊與 Kernel 調優](19-labs/infra-operations-handbook.md)

## 20｜六大公有雲與混合雲

* [六大公有雲選型與共用架構](20-cloud/multi-cloud.md)
* [混合雲內網架構：地端 IDC、專線與六大公有雲](20-cloud/hybrid-network.md)
* [AWS：EC2、VPC、EKS、S3 與 IAM](20-cloud/aws.md)
* [GCP：Compute Engine、GKE、Cloud Storage 與 IAM](20-cloud/gcp.md)
* [Azure：VM、VNet、AKS、Blob 與 Entra ID](20-cloud/azure.md)
* [阿里雲：ECS、VPC、ACK、OSS 與 RAM](20-cloud/alibaba.md)
* [騰訊雲：CVM、VPC、TKE、COS 與 CAM](20-cloud/tencent.md)
* [華為雲：ECS、CCE、EVS、OBS 與 IAM](20-cloud/huawei.md)
* [FinOps：多雲成本、標籤、容量與預算](20-cloud/finops.md)

## 21｜Windows Server 與企業 IT

* [Windows Server：角色、服務、事件及更新](21-windows/windows-basics.md)
* [Active Directory、DNS、GPO 與企業身分](21-windows/ad-dns.md)
* [IIS：網站、Application Pool、TLS 與排障](21-windows/iis.md)
* [Windows 遠端管理：RDP、WinRM、WorkSpaces 與備份](21-windows/windows-remote.md)

## 22｜Shell、PowerShell、Python 與自動化

* [Bash：變數、條件、迴圈、錯誤與安全執行](22-scripting/bash.md)
* [PowerShell：物件 Pipeline、錯誤控制與主機清冊](22-scripting/powershell.md)
* [Python：API、JSON、Timeout 與維運工具](22-scripting/python.md)
* [維運自動化設計：安全批次、冪等、重試與 Audit](22-scripting/automation-design.md)

## 23｜網路設備與基礎架構進階治理

* [TCP/IP、VLAN、Routing、DNS、NAT 與 Firewall](23-network-ops/network-fundamentals.md)
* [Switch、Router、Firewall 與設備配置管理](23-network-ops/network-device-management.md)
* [DNS、TLS、憑證鏈與 Web 速度排查](23-network-ops/dns-tls.md)
* [機房、RAID、SAN/NAS、VM 與容量維護](23-network-ops/datacenter-storage.md)
* [防火牆與網路安全規則：從需求到驗證](23-network-ops/network-security-lab.md)

## 24｜資料庫與 NoSQL 進階 HA、備份、調校

* [PostgreSQL HA：Streaming Replication、WAL、PITR 與故障切換](24-data-ha/postgresql-ha.md)
* [MySQL HA：GTID、Binlog、Replica 與 PITR](24-data-ha/mysql-ha.md)
* [TiDB、TiKV、PD、TiCDC：叢集與同步故障](24-data-ha/tidb-ha.md)
* [ClickHouse HA：Keeper、Replication、Sharding 與 Merge](24-data-ha/clickhouse-ha.md)
* [Apache Doris HA：FE、BE、Tablet、Compaction 與 Backup](24-data-ha/doris-ha.md)
* [SQLite 進階：WAL、Lock、Checkpoint 與一致性備份](24-data-ha/sqlite-backup.md)
* [Redis / Valkey HA：Replication、Sentinel、Cluster 與 Eviction](24-data-ha/redis-valkey-ha.md)
* [MongoDB HA：Replica Set、Election、Oplog 與備份](24-data-ha/mongodb-ha.md)
* [資料庫效能排查：EXPLAIN、Lock、Index、I/O 與連線池](24-data-ha/query-tuning.md)

## 25｜MQ 進階 HA、訊息可靠性與效能

* [Kafka Production：KRaft、ISR、Consumer Lag 與容量](25-mq-ha/kafka-ha.md)
* [RabbitMQ Production：Quorum Queue、Confirm、Prefetch 與 DLQ](25-mq-ha/rabbitmq-ha.md)
* [ActiveMQ Classic / Artemis HA、JMS、Store 與重送](25-mq-ha/activemq-ha.md)
* [Pulsar Production：Broker、BookKeeper、Metadata 與 Backlog](25-mq-ha/pulsar-ha.md)
* [RocketMQ Production：Broker 複寫、Proxy、Retry 與 DLQ](25-mq-ha/rocketmq-ha.md)
* [NATS JetStream：Cluster、Replica、Consumer 與儲存](25-mq-ha/nats-ha.md)
* [訊息可靠性：At-least-once、冪等、Outbox 與 DLQ](25-mq-ha/delivery-semantics.md)

## 26｜進階案例、演練與新人實戰

* [故障演練：網站 502 / 503 / 504](26-practice/incident-web.md)
* [故障演練：Kubernetes Pending、CrashLoop 與 Service 無回應](26-practice/incident-k8s.md)
* [故障演練：資料庫慢查詢與 MQ 積壓](26-practice/incident-db-mq.md)
* [演練：版本發布、Smoke Test、回滾與資料相容性](26-practice/release-lab.md)
* [DR 演練：以實際還原驗證 RTO / RPO](26-practice/disaster-recovery-drill.md)
* [新人 30 天學習與驗收清單](26-practice/learning-checklist.md)

## 27｜HA 與備份還原實作 Lab

* [PostgreSQL 雙節點 Streaming Replication 實作](27-ha-labs/postgresql-replication.md)
* [Redis 雙節點 Replication 實作](27-ha-labs/redis-replication.md)
* [PostgreSQL 備份還原與資料比對實作](27-ha-labs/postgresql-restore.md)

## 28｜IT 技術名詞解說

* [基礎架構、作業系統與可靠性 名詞解說](28-glossary/fundamentals.md)
* [網路、六大公有雲與混合雲專線 名詞解說](28-glossary/network-cloud.md)
* [容器、Kubernetes 與平台工程 名詞解說](28-glossary/containers.md)
* [資料庫、NoSQL 與儲存引擎 名詞解說](28-glossary/data.md)
* [訊息佇列、串流與分散式傳遞 名詞解說](28-glossary/messaging.md)
* [監控、日誌、告警與可觀測性 名詞解說](28-glossary/observability.md)
* [Git、交付、自動化、資安與企業 IT 名詞解說](28-glossary/delivery-security.md)

## 29｜Cluster Management 集群與大規模主機治理

* [集群管理入門：Cluster、Quorum、HA、Fencing 與故障域](29-cluster-management/fundamentals.md)
* [大型主機群管理：CMDB、AWX、Ansible 與千台主機批次治理](29-cluster-management/fleet.md)
* [虛擬化集群：Proxmox、VMware vSphere、HA 與 VM 遷移](29-cluster-management/virtualization.md)
* [Kubernetes 集群管理：HA 控制平面、Node Pool、擴縮容與升級](29-cluster-management/kubernetes-lifecycle.md)
* [etcd 與分散式共識：成員、Leader、Snapshot 與 Quorum 復原](29-cluster-management/etcd-consensus.md)
* [儲存集群管理：Ceph、vSAN、分散式儲存與容量重建](29-cluster-management/storage.md)
* [Linux 與 Windows 服務集群：Pacemaker、Corosync、WSFC](29-cluster-management/service-ha.md)
* [DB、NoSQL 與 MQ 集群統一維運：複寫、分片、選主與資料保護](29-cluster-management/data-mq.md)
* [多集群管理：Rancher、GitOps、地端與六大公有雲](29-cluster-management/multi-cluster.md)
* [集群維運 Runbook：巡檢、維護、擴容、監控、升級與事故管理](29-cluster-management/operations.md)
* [集群管理實戰 Lab：Quorum、N+1 容量與批次停損計算](29-cluster-management/lab.md)
* [集群管理專業名詞索引與常見混淆](29-cluster-management/glossary.md)

## 30｜Azure DevOps 企業交付與離線 CI/CD

* [Azure DevOps 企業導入：Services、Server、Repos、Pipeline 與交付治理](30-azure-devops/overview.md)
* [Classic 與 YAML Pipeline：模板化、四環境部署、簽核與回滾](30-azure-devops/pipelines.md)
* [Azure Repos、Branch Policies 與 SVN 轉 Git 遷移 SOP](30-azure-devops/repos-migration.md)
* [Self-hosted Agents：Windows、Linux、Pool、離線準備及異常排查](30-azure-devops/agents.md)
* [無外網建置：Azure Artifacts、Nexus、Harbor、NuGet、Maven 與 npm](30-azure-devops/offline-build.md)
* [Windows IIS、Linux 與 Kubernetes 自動部署與回復設計](30-azure-devops/deployment.md)
* [DevSecOps、Quality Gate、建置失敗排查與客戶技術輔導](30-azure-devops/security-troubleshooting.md)

## 31｜互動式技術實驗室

* [10 個架構動畫、故障模擬與語音解說](31-interactive-labs/README.md)
