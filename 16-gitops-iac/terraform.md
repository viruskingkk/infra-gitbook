# Terraform：Provider、State、Plan、Apply

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| State | Terraform state | Terraform 記錄資源與配置關聯的狀態資料。 | 可能含敏感資訊，需要保護與鎖定。 |
| Provider | Terraform provider | Terraform 與平台 API 溝通的外掛。 | AWS、Kubernetes provider。 |
| Plan | Terraform plan | 預覽基礎架構變更。 | 審核將新增、更新或刪除哪些資源。 |
| Apply | Terraform apply | 執行 Terraform 變更。 | 依核准 plan 與身份執行。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| CD | Continuous Delivery / Continuous Deployment | 持續交付／持續部署；將已驗證變更送往可發布狀態或自動上線。 | 是否需要人工核准視制度。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| Drift | Configuration drift | 配置漂移；實際資源與已宣告配置產生差異。 | 手動改 deployment 導致 OutOfSync。 |
| CLI | Command-Line Interface | 命令列介面。 | kubectl、aws cli。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 基礎設施即程式碼與變更審核。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Terraform 管理 infrastructure desired state；state 將資源與配置關聯。State 可能含敏感資訊。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Configuration"]
  N1["Init"]
  N2["Plan"]
  N3["Approval"]
  N4["Apply"]
  N5["State"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
  N4 --> N5
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

安裝官方 Terraform CLI；使用下方 local terraform_data 範例（無雲端資源）。正式雲端需 backend、身份、provider 版本與成本核准。

**完整可複製練習配置：** [開啟 Lab](../19-labs/ci-iac.md)。

### 操作指令／查詢範例

```bash
terraform version
terraform init
terraform fmt -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

## 4. 怎麼知道成功？

terraform show 檢查結果；Lab state 只留在本機。Plan 檔不可上傳公開 repo。

## 5. Kubernetes／容器部署方法

Terraform 可管理 K8s/cloud 資源，但不與 Argo CD 同時管理相同物件；明確 ownership。

## 6. 維護、調校與排障

pin provider/module、remote state 加密/鎖定、review plan、drift detection、import 與 destroy 審核。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://developer.hashicorp.com/terraform/docs)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 互動動畫與故障演練

### Terraform 自助式 EKS

![Terraform 自助式 EKS](../.gitbook/assets/lab-terraform.svg)

[開啟互動播放器：Terraform 自助式 EKS](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#terraform) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** Plan 含非預期 destroy：停止審核；確認 state、resource address 與變更原因，不執行 apply。
