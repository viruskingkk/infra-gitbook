# Azure Repos、Branch Policies 與 SVN 轉 Git 遷移 SOP

> 公開教學與隔離 Lab。實際版本、授權、網路、憑證與正式環境權限須先確認；下列並非特定客戶實際部署紀錄。

## 1. 專業名詞
SVN（Subversion）是集中式版本控制；Git 是分散式版本控制。PR（Pull Request）是合併請求；Branch Policy 是保護分支的規則；Git LFS（Large File Storage）管理大檔案的指標及外部內容；SVN externals 是 SVN 參照其他目錄／庫的機制，不會自動等價成 Git submodule。

## 2. Azure Repos 基線
在 Repos → Branches 的 main Branch Policies 設最低 reviewer、build validation、comment resolution、限制合併方式與適用 path；Project/Repo Security 限制 force push、bypass policies、管理員與服務身份。保留緊急例外流程，必須稽核；不可只設定 UI policy 就認為所有 privileged user 無法繞過。PR 建置結果與 PROD 環境核准是兩個不同關卡。

## 3. SVN 遷移流程
```mermaid
flowchart LR
 I["Inventory / backup"] --> M["Authors + layout mapping"]
 M --> T["Trial migration"]
 T --> V["History / content validation"]
 V --> F["Freeze SVN writes"]
 F --> S["Final sync"]
 S --> G["Git branch policies"]
 G --> H["Handover / SVN read-only"]
```

- 盤點 trunk/branches/tags、作者、歷史、externals、binary、大檔、空目錄、權限、hook、CI 及 secrets。
- 先保存核准備份及 SVN revision baseline，定義歷史保留範圍與遷移工具。
- 使用隔離 Git repo 試跑；核對分支與 tag 的實際轉換方式，必要時將 remote refs 轉成真正 Git branch/tag，不能假定 git svn 自動完成。
- 停止舊 SVN 寫入、最後增量同步、再驗收，才切換 remote 及 CI。保留舊 repo 唯讀與緊急方案，切換後若 Git 已有新提交，回到 SVN 需有資料協調流程。

## 4. git svn 教學指令
僅在經核准測試 SVN，先建立完整 authors.txt；此為標準 layout 示例，非標準 SVN 必須調整。
```bash
git svn clone --stdlayout --authors-file=authors.txt \
  https://svn.lab.example/repo demo-migration
cd demo-migration
git log --all --oneline -20
git branch -a
git for-each-ref refs/remotes/
git fsck --full
# 先人工核對及轉換 branch/tag，確認 migration mapping
# 凍結寫入後，在對應 Git SVN 目錄：
git svn fetch
```

不包含自動 push，因真實 branch/tag/ref 轉換與權限需審核。驗收最新檔案 hash、歷史 mapping、抽樣 revision、作者、分支/tag、LFS/externals、build output、權限與開發者操作。官方：[SVN migration](https://learn.microsoft.com/en-us/azure/devops/repos/git/perform-migration-from-svn-to-git)、[Branch Policies](https://learn.microsoft.com/en-us/azure/devops/repos/git/branch-policies)。
