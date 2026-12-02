# GitLab CI：Stages、Rules、Runner 與部署

> **學習目標：** 從驗證到可控的多環境交付。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

CI 以 .gitlab-ci.yml 定義 stages/jobs；rules 控制何時執行，Runner executor 決定執行環境。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Commit"]
  N1["Validate"]
  N2["Build"]
  N3["Deploy stage"]
  N4["Approval prod"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用 Lab repo 及可用 runner；加入下方 .gitlab-ci.yml 最小範例，先做 validate 再加入部署。

**完整可複製練習配置：** [開啟 Lab](../19-labs/ci-iac.md)。

### 操作指令／查詢範例

```bash
git diff --check
# 在 GitLab CI Lint 驗證 .gitlab-ci.yml
```

## 4. 怎麼知道成功？

確認正常 commit 通過、測試失敗會阻止後續 stage；protected variables 不暴露給不可信 branch。

## 5. Kubernetes／容器部署方法

GitLab Runner Kubernetes executor 需受限 ServiceAccount、namespace、resource quota；部署使用 agent 或短效身份，不能將 kubeconfig 寫入 repo。

## 6. 維護、調校與排障

使用 rules、needs、cache/artifact 區分、環境核准、resource_group 避免並行部署競爭，建立 smoke/rollback。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.gitlab.com/ci/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
