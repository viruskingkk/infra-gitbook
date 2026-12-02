# GitHub 與 GitHub Actions：CI、Artifacts、環境

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| Runner | Runner | 執行 CI jobs 的程式或執行環境。 | GitLab Runner、GitHub Actions runner。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| PR | Pull Request | 拉取請求；提出變更供審核及合併。 | GitHub PR。 |
| Artifact | Artifact | 工作產出；可保存的建置或測試結果。 | image、報告或二進位檔案。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| YAML | YAML Ain't Markup Language | 常用人類可讀配置格式。 | Kubernetes manifest 與 pipeline。 |
| OIDC | OpenID Connect | 建立於 OAuth 2.0 之上的身分驗證協定。 | CI 取得支援的聯邦工作負載身份。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** GitHub Repo、PR 與工作流程。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

GitHub 提供 repo、Pull Request；Actions 使用 workflow YAML 定義 jobs/steps。Hosted runner 與 self-hosted runner 信任邊界不同。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Push / PR"]
  N1["Workflow"]
  N2["Runner"]
  N3["Test"]
  N4["Artifact"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

建立測試 repo，加入下方 workflow 範例。採最小 permissions，僅使用測試資料，檢查 Actions 使用額度。

**完整可複製練習配置：** [開啟 Lab](../19-labs/ci-iac.md)。

### 操作指令／查詢範例

```bash
git status
git diff --check
# .github/workflows/ci.yml 見下方完整範例
```

## 4. 怎麼知道成功？

在 Actions 頁確認 job success、log 及失敗的測試能使 job fail。

## 5. Kubernetes／容器部署方法

Runner 可部署於 K8s（Actions Runner Controller 等支援方案）；需隔離 untrusted PR、限制服務帳號，不暴露 cluster-admin。

## 6. 維護、調校與排障

固定 action SHA 或依組織核准版本、OIDC 短效雲端身份、環境 approval、artifact retention、runner 更新。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.github.com/en/actions)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
