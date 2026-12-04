# Azure DevOps 企業導入：Services、Server、Repos、Pipeline 與交付治理

> 公開教學與隔離 Lab。實際版本、授權、網路、憑證與正式環境權限須先確認；下列並非特定客戶實際部署紀錄。

## 1. 專業名詞
| 名詞 | 全名／中文 | 白話用途 |
|---|---|---|
| ADO | Azure DevOps | 原始碼、工作項目、建置、測試與交付平台，不等同 Azure VM |
| CI/CD | Continuous Integration / Continuous Delivery or Deployment | 持續整合及交付或部署 |
| Agent | 執行代理程式 | 領取工作並執行任務 |
| Pool | 代理池 | 一組可承接工作之 Agent |
| Artifact | 建置產物 | ZIP、JAR、binary 或其他核准產出 |
| Feed | 套件來源 | NuGet/npm/Maven 等套件儲存或代理來源 |
| Service connection | 服務連線 | 受控授權讓 Pipeline 存取外部資源 |

## 2. 選型
| 項目 | Azure DevOps Services | Azure DevOps Server |
|---|---|---|
| 管理平台 | Microsoft 託管 | 企業自行管理內網伺服器 |
| Agent | Hosted 或 Self-hosted（依授權與連線） | Self-hosted |
| 完全隔離網路 | 無法無連線取得 SaaS job | 可規劃內網平台、內部 feed 及離線更新 |
| 更新 | SaaS 持續演進 | 依 Server 版本、更新及相容矩陣 |
| 維運 | 企業仍管理身份、權限、流程及 Agent | 加上 SQL、平台備份、更新、TLS、容量、DR |

先詢問客戶「沒有外網」是禁止所有 Internet、禁止 package registry，還是僅部署區封閉。三種情況的設計不同；不能以 SaaS Agent 自稱 air-gapped。

```mermaid
flowchart LR
 RD["Developer / PR"] --> R["ADO Repos / policies"]
 R --> B["Build agent pool"]
 F["Internal package feed"] --> B
 B --> A["Versioned artifact + checksums"]
 A --> S["Security / quality policy"]
 S --> G["Environment approval"]
 G --> D["Separate deployment agents"]
 D --> W["IIS / Linux / Kubernetes"]
 W --> V["Smoke / monitoring / audit"]
```

## 3. 導入流程
1. 盤點 Server/Services、版本、Repo、Classic/YAML、Agent、套件、網路、目標主機、身份、資安與交付責任。
2. 用非正式單一專案建立最小完整交付：commit→build→test→artifact→部署→smoke→回復。
3. 定義 Repo/Branch Policy、環境、pool、service connection、variables、secret、核准與 artifact retention。
4. 先完成權限及失敗驗收，再將模板逐步推廣。不可將 PROD 憑證交給不可信 PR build。
5. 建立稽核、排障手冊、教育訓練、容量基準與變更紀錄。

## 4. 平台日常維護
| 面向 | 檢查 |
|---|---|
| ADO Server | application tier、SQL、備份/還原、憑證、容量、版本更新 |
| Agent | online、queue、capability、工作目錄、工具鏈、服務身份 |
| Pipeline | 成功率、排隊/執行時間、失敗類型、artifact retention |
| Identity | 群組、pool/service connection 權限、緊急存取、token 生命週期 |
| 交付 | 版本、核准、scan、業務 smoke、回復證據 |

參考：[Microsoft Azure DevOps](https://learn.microsoft.com/en-us/azure/devops/)、[核心概念](https://learn.microsoft.com/en-us/azure/devops/pipelines/get-started/key-pipelines-concepts)、[Agents](https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/agents)。
