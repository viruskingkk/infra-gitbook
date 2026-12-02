# Git、交付、自動化、資安與企業 IT｜名詞解說

每項保留英文常用名稱，提供中文白話解釋與實務例子。縮寫可能在不同產品有不同意思，請按文章語境閱讀。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 實際例子或注意事項 |
| --- | --- | --- | --- |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| Commit | Commit | 版本控制中的變更快照紀錄。 | 可追蹤某次配置更新。 |
| Branch | Branch | 分支；指向一條開發歷史的可移動參照。 | feature branch。 |
| PR | Pull Request | 拉取請求；提出變更供審核及合併。 | GitHub PR。 |
| MR | Merge Request | 合併請求；GitLab 的變更審核流程。 | 需通過 pipeline。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| CD | Continuous Delivery / Continuous Deployment | 持續交付／持續部署；將已驗證變更送往可發布狀態或自動上線。 | 是否需要人工核准視制度。 |
| CI/CD | Continuous Integration / Continuous Delivery or Deployment | 持續整合及交付／部署的工程流程。 | 測試、建置、核准、發布、驗證。 |
| Pipeline | Pipeline | 工作流水線；依條件執行一系列任務。 | GitLab validate→deploy。 |
| Runner | Runner | 執行 CI jobs 的程式或執行環境。 | GitLab Runner、GitHub Actions runner。 |
| Artifact | Artifact | 工作產出；可保存的建置或測試結果。 | image、報告或二進位檔案。 |
| GitOps | GitOps | 以版本控制保存期望狀態，透過控制器等方式持續調和。 | Argo CD 監看 Git 與 Kubernetes 差異。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| Drift | Configuration drift | 配置漂移；實際資源與已宣告配置產生差異。 | 手動改 deployment 導致 OutOfSync。 |
| Helm Chart | Helm chart | Kubernetes 套件模板、預設值與中繼資料的集合。 | helm template 渲染 YAML。 |
| Values | Helm values | Helm chart 的參數輸入。 | 各環境 replicas 或 resource 不同。 |
| Overlay | Kustomize overlay | 覆蓋層；在共用 base 上套用環境差異。 | overlays/prod。 |
| Provider | Terraform provider | Terraform 與平台 API 溝通的外掛。 | AWS、Kubernetes provider。 |
| State | Terraform state | Terraform 記錄資源與配置關聯的狀態資料。 | 可能含敏感資訊，需要保護與鎖定。 |
| Plan | Terraform plan | 預覽基礎架構變更。 | 審核將新增、更新或刪除哪些資源。 |
| Apply | Terraform apply | 執行 Terraform 變更。 | 依核准 plan 與身份執行。 |
| Inventory | Ansible inventory | 清冊；定義受管主機與分組。 | 按環境及故障域分批。 |
| Playbook | Ansible playbook | 以 YAML 定義自動化任務的檔案。 | 主機巡檢。 |
| Role | Role | 依語境為 Ansible 任務組織單位或權限角色。 | Ansible role 重用配置，IAM role 控制存取。 |
| AWX | AWX | Ansible 自動化的 Web/API、權限及任務治理平台。 | Job Template、Inventory、Audit。 |
| Job Template | Job template | AWX 可重複執行的工作配置。 | 限定 playbook、清冊與憑證。 |
| Execution Environment | Execution environment | Ansible 執行環境；封裝自動化所需依賴。 | 避免各執行節點版本不一致。 |
| Webhook | Webhook | 事件發生時由服務主動呼叫指定 HTTP endpoint。 | Git push 觸發 CI。 |
| API | Application Programming Interface | 應用程式介面；定義系統間的呼叫方式。 | CLI 或自動化呼叫雲端 API。 |
| CLI | Command-Line Interface | 命令列介面。 | kubectl、aws cli。 |
| GUI | Graphical User Interface | 圖形使用者介面。 | Redis Insight 或 AWX。 |
| JSON | JavaScript Object Notation | 常用結構化資料交換格式。 | API response。 |
| YAML | YAML Ain't Markup Language | 常用人類可讀配置格式。 | Kubernetes manifest 與 pipeline。 |
| Idempotent | Idempotent | 冪等；重複執行不應引入額外不必要變更。 | Ansible 將套件維持在已安裝狀態。 |
| Audit | Audit | 稽核；記錄並查核誰在何時做了什麼。 | 審核正式環境部署紀錄。 |
| DEV | Development | 開發環境。 | 使用合成資料驗證功能。 |
| QA | Quality Assurance | 品質保證；測試與驗證流程或環境。 | 整合、回歸測試。 |
| Stage | Staging | 預備或整合驗證環境；定義依組織。 | 驗證 artifact 與設定。 |
| UAT | User Acceptance Testing | 使用者驗收測試。 | 業務確認核心情境。 |
| PROD | Production | 正式營運環境。 | 真實客戶與資料，受控發布。 |
| SSO | Single Sign-On | 單一登入；以共用身分系統登入支援的應用。 | 企業 IdP 整合。 |
| MFA | Multi-Factor Authentication | 多因素驗證。 | 密碼加安全金鑰或其他獨立因素。 |
| OIDC | OpenID Connect | 建立於 OAuth 2.0 之上的身分驗證協定。 | CI 取得支援的聯邦工作負載身份。 |
| OAuth | OAuth 2.0 | 授權框架；讓應用取得受限資源存取權。 | 本身不是完整身分驗證協定。 |
| PAM | Privileged Access Management | 特權存取管理。 | 堡壘機、核准及操作稽核。 |
| KMS | Key Management Service | 金鑰管理服務。 | 管理加密金鑰及存取政策。 |
| Least privilege | Least privilege | 最小權限原則；只授予完成任務所需權限。 | 限制部署身份只能寫入指定環境。 |
| CVE | Common Vulnerabilities and Exposures | 公開弱點識別編號體系。 | 掃描報告需確認受影響版本與可利用條件。 |
| JA3 | JA3 TLS fingerprint | 依 TLS ClientHello 特徵建立的指紋方法。 | 可作異常流量訊號，不足以確認身份。 |
| DDoS | Distributed Denial of Service | 分散式阻斷服務；大量來源或流量耗盡服務能力。 | 邊緣防護、限流與容量治理。 |
| CMDB | Configuration Management Database | 配置管理資料庫；保存 IT 資產、關係與配置資料。 | 記錄主機、電路與服務 owner。 |
| AD | Active Directory | Microsoft 目錄服務家族；本文多指 AD DS 地端網域服務。 | 網域帳號、電腦及群組。 |
| AD DS | Active Directory Domain Services | Active Directory 網域服務。 | Domain Controller 提供網域認證及目錄。 |
| GPO | Group Policy Object | 群組原則物件；管理網域電腦及使用者設定。 | 套用公司安全基線。 |
| OU | Organizational Unit | 組織單位；AD 目錄內的管理分組。 | 委派管理及 GPO，不是獨立安全邊界。 |
| LDAP | Lightweight Directory Access Protocol | 輕量目錄存取協定。 | 查詢目錄中的使用者與群組。 |
| Kerberos | Kerberos | 使用票證的網路認證協定。 | AD 網域認證需正確 DNS/時間。 |
| IIS | Internet Information Services | Microsoft Web 伺服器。 | 網站 binding 與 application pool。 |
| RDP | Remote Desktop Protocol | 遠端桌面協定。 | 透過受控私網管理 Windows。 |
| WinRM | Windows Remote Management | Windows 遠端管理服務。 | PowerShell Remoting 常用 WSMan/WinRM。 |
| NTP | Network Time Protocol | 網路時間協定。 | 維持主機時間一致，避免認證與日誌問題。 |
| NOC | Network Operations Center | 網路營運中心。 | 專線事件及電信商聯絡窗口。 |
| SOC | Security Operations Center | 資安營運中心。 | 事件監控、分級、調查及應變。 |

[回到技術名詞索引](README.md)
