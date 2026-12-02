# Terraform 自助式建置與 IaC

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| Plan | Terraform plan | 預覽基礎架構變更。 | 審核將新增、更新或刪除哪些資源。 |
| Apply | Terraform apply | 執行 Terraform 變更。 | 依核准 plan 與身份執行。 |
| State | Terraform state | Terraform 記錄資源與配置關聯的狀態資料。 | 可能含敏感資訊，需要保護與鎖定。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


## 我的實績

曾自行實作可從 Web 介面選擇架構的 Terraform EKS 建置工具，將環境建置時間從約 3～4 天縮短至 1 天。這是過往案例，不代表所有叢集或架構都能在一天完成。

```mermaid
graph LR
  U[Self-service UI] --> V[Schema validation]
  V --> P[Terraform plan]
  P --> A[Approval]
  A --> I[Apply]
  I --> T[Verification / Inventory]
```

## 設計取捨

UI 只接受受支援的規格參數，不允許任意 shell 或 Terraform 程式碼輸入。後端保存參數版本及請求識別碼；Plan 與 Apply 需在可信執行環境中使用受控身份，避免以個人長效金鑰執行。

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
# 真正的 plan 需初始化已核准的 backend、身份及變數
# terraform plan -out=tfplan
```

Plan 及 State 可能含敏感資訊，不應上傳公開 Git。Remote state 需依 backend 支援配置鎖定、加密、版本及存取控制。

## 建置驗收

- 參數可重現、模組有版本、變更可審查。
- Plan 與 Apply 對應同一已核准版本，避免漂移。
- 驗證節點、網路、權限及監控，不以 terraform apply 成功作為唯一標準。
- 盤點故障時的修復方式；destroy 為獨立高風險流程。
