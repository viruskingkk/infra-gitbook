# DEV / QA / Stage / UAT / PROD 環境與發布流程

> **學習目標：** 環境隔離、版本提升、核准及回滾。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

DEV 快速驗證；QA/Stage 整合測試；UAT 業務驗收；PROD 正式營運。組織可能合併部分環境，不能把名稱當作固定制度。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["DEV"]
  N1["QA / Stage"]
  N2["UAT"]
  N3["PROD"]
  N4["Verify"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

以 Git 建立 base 與各環境 overlay；定義 owner、資料分類、環境網路、憑證來源與批准人。建置一次 immutable artifact，經驗證後以 digest 提升版本。

### 操作指令／查詢範例

```bash
kubectl config current-context
kubectl get deploy -n demo-stage
kubectl rollout status deployment/demo-web -n demo-stage --timeout=120s
```

## 4. 怎麼知道成功？

核對 image digest、配置差異、功能測試、資料遷移相容性及回滾條件。

## 5. Kubernetes／容器部署方法

以 namespace、RBAC、NetworkPolicy、Quota 或獨立叢集隔離；Prod 使用受控 Pipeline 身份，非個人長期 cluster-admin。

## 6. 維護、調校與排障

保留發布證據與事故紀錄。緊急修補仍須記錄核准；資料庫不可逆變更需獨立回復策略。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/concepts/security/multi-tenancy/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
