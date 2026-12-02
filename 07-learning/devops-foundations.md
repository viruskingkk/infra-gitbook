# DevOps：從需求到可回滾的交付

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| DevOps | Development and Operations | 整合開發與維運的協作與交付方式，不是單一工具。 | 透過 CI/CD 減少人工發布。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| CD | Continuous Delivery / Continuous Deployment | 持續交付／持續部署；將已驗證變更送往可發布狀態或自動上線。 | 是否需要人工核准視制度。 |
| Artifact | Artifact | 工作產出；可保存的建置或測試結果。 | image、報告或二進位檔案。 |
| Smoke Test | Smoke Test | 冒煙測試；快速確認部署後核心功能可用。 | HTTP 200 加上關鍵交易驗證。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| Commit | Commit | 版本控制中的變更快照紀錄。 | 可追蹤某次配置更新。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
