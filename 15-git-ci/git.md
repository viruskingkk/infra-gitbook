# Git 基礎：分支、Commit、Merge、Review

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
