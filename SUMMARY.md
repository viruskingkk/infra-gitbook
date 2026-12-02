# Table of contents

* [首頁](README.md)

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
