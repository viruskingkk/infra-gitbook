# GitLab：Repo、Merge Request、Registry 與 Runner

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
