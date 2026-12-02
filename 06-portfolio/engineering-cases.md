# 我的工程實績與作品集索引

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Infra | Infrastructure | 基礎架構；提供運算、網路、儲存等服務底座。 | 例如管理 VM、機房與雲端資源。 |
| DevOps | Development and Operations | 整合開發與維運的協作與交付方式，不是單一工具。 | 透過 CI/CD 減少人工發布。 |
| SRE | Site Reliability Engineering | 網站可靠性工程；以軟體工程方法提升服務可靠性。 | 用 SLO 衡量使用者體驗。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| OPS | Operations | 維運；維持服務正常運作的日常工作。 | 巡檢、值班、變更及事故處理。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| GitOps | GitOps | 以版本控制保存期望狀態，透過控制器等方式持續調和。 | Argo CD 監看 Git 與 Kubernetes 差異。 |
| AWX | AWX | Ansible 自動化的 Web/API、權限及任務治理平台。 | Job Template、Inventory、Audit。 |
| CLI | Command-Line Interface | 命令列介面。 | kubectl、aws cli。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


這一章將過往已完成或參與的案例與可供參考的方案分開，方便讀者了解實作範圍。量化數據來自個人經歷，並非第三方稽核報告。

| 實務案例 | 已知成果 | 相關文章 |
|---|---|---|
| AWX 集中治理 | 1,000+ 台受管；一項批次作業 1–2 天至 30 分鐘 | [AWX](../03-automation/awx-fleet.md) |
| Terraform Web 自助工具 | EKS 建置約 3–4 天至 1 天 | [Terraform](../02-platform/terraform-self-service.md) |
| GitOps 與 OPS HUB | 正式部署及回滾；整體流程降低 80%+ Production SSH/CLI 需求 | [OPS HUB](../03-automation/operations-portal.md) |
| GCP 直播 | 60,000+ 同時在線，100+ Auto Scaling 主機 | [容量](../05-enterprise/capacity-cost.md) |
| AI 日誌分析 | 一個事故修復案例縮短至 1 小時內 | [事故應變](../04-reliability/incident-response.md) |
| 支付與賽事資料 | 三方／四方支付維運、資料庫跨客戶同步 | [交易可靠性](../05-enterprise/database-payment.md) |

跨機房遷移、大規模企業治理與地端 Kubernetes 章節是通用設計方法，不代表已完成某特定企業的專案。

## 公開作品

- [個人履歷與作品集](https://viruskingkk.github.io/resume/)
- [GitHub](https://github.com/viruskingkk)
- [GitOps Config Viewer](https://github.com/viruskingkk/gitops-config-viewer)
- [OPS Dashboard](https://github.com/viruskingkk/ops_dashboard)

公開 repo 的存在不代表每個 repo 都是上述正式環境實績的完整原始碼。實際功能、部署狀態與授權以各 repo 說明及驗證為準。
