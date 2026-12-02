# Git 基礎：分支、Commit、Merge、Review

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| Commit | Commit | 版本控制中的變更快照紀錄。 | 可追蹤某次配置更新。 |
| Branch | Branch | 分支；指向一條開發歷史的可移動參照。 | feature branch。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| Stage | Staging | 預備或整合驗證環境；定義依組織。 | 驗證 artifact 與設定。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 版本管理與協作。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Git 是分散式版本控制；GitHub/GitLab/Gitea 是平台。commit 只包含已 stage 的變更。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Working tree"]
  N1["Staging"]
  N2["Commit"]
  N3["Remote"]
  N4["Review"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

安裝 Git；在空白目錄 git init，建立 README、add、commit。不要將密碼、金鑰、資料庫 dump 提交。

### 操作指令／查詢範例

```bash
git status
git diff
git add README.md
git commit -m 'docs: initialize lab'
git log --oneline
```

## 4. 怎麼知道成功？

commit 記錄正確；git diff --check 確認格式。使用 revert 反向提交，避免對共用 branch 強制改歷史。

## 5. Kubernetes／容器部署方法

Git 管理 manifest/IaC，K8s 不需安裝 Git server。使用最小權限 deploy token 及 branch protection。

## 6. 維護、調校與排障

設定 review、CI、tag、CODEOWNERS（平台支援時）與 secret scan；token 洩漏須輪替，不只刪 commit。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://git-scm.com/doc)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
