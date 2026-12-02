# GitLab：Repo、Merge Request、Registry 與 Runner

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Runner | Runner | 執行 CI jobs 的程式或執行環境。 | GitLab Runner、GitHub Actions runner。 |
| Registry | Container registry | 映像倉庫；存放與分發容器 image。 | Harbor、ECR。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| MR | Merge Request | 合併請求；GitLab 的變更審核流程。 | 需通過 pipeline。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| CD | Continuous Delivery / Continuous Deployment | 持續交付／持續部署；將已驗證變更送往可發布狀態或自動上線。 | 是否需要人工核准視制度。 |
| CI/CD | Continuous Integration / Continuous Delivery or Deployment | 持續整合及交付／部署的工程流程。 | 測試、建置、核准、發布、驗證。 |
| Pipeline | Pipeline | 工作流水線；依條件執行一系列任務。 | GitLab validate→deploy。 |
| Helm Chart | Helm chart | Kubernetes 套件模板、預設值與中繼資料的集合。 | helm template 渲染 YAML。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 整合程式碼、CI/CD 與容器倉庫。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

GitLab 可 self-managed 或 SaaS；Runner 負責實際執行 jobs，server 與 runner 分開維護。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["GitLab"]
  N1["Pipeline"]
  N2["Runner"]
  N3["Registry / Deploy"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

先使用既有 GitLab 或官方 Omnibus/容器安裝（選相容 release），設定 external_url、TLS、持久化、備份；不要暴露未初始化服務。

### 操作指令／查詢範例

```bash
git remote -v
# 使用 GitLab 管理介面檢查 Runner 與 Pipeline 狀態
```

## 4. 怎麼知道成功？

建立測試 repo，提交 .gitlab-ci.yml；確認 MR pipeline、registry 權限及 runner tags。

## 5. Kubernetes／容器部署方法

GitLab Helm chart 是多元件部署，需外部/內部 DB、object storage、Ingress、TLS、backup；Runner chart 可獨立安裝。

## 6. 維護、調校與排障

管理 runner isolation、concurrency、registry retention、artifacts、DB backup、upgrade path、protected branches。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.gitlab.com/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
