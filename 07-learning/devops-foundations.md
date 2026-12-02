# DevOps：從需求到可回滾的交付

> **學習目標：** 版本、測試、建置、發布、回饋。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

DevOps 是協作與交付方法，不是特定工具或職稱。CI 確保變更可整合，CD 讓已驗證版本安全交付。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Commit"]
  N1["Test"]
  N2["Build"]
  N3["Deploy"]
  N4["Observe"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

建立小型 Git repo，先寫測試與 lint，再建置容器、保存 artifact 與 digest，最後增加部署核准及 smoke test。

### 操作指令／查詢範例

```bash
git status
git diff --check
git log -5 --oneline
```

## 4. 怎麼知道成功？

能指出哪個 commit、artifact、環境及驗證結果對應本次 release。

## 5. Kubernetes／容器部署方法

CD 使用限定 namespace 的 service account；環境配置使用 Helm/Kustomize，secret 不進 Git。

## 6. 維護、調校與排障

跟蹤交付前置時間、變更失敗率、部署頻率與復原時間；避免追求部署次數而犧牲品質。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://dora.dev/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
