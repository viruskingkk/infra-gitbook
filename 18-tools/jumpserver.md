# JumpServer：堡壘機、資產與稽核

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| JumpServer | JumpServer | 集中管理特權存取、資產與工作階段稽核的堡壘機平台。 | 工程師透過核准入口連線至主機。 |
| Session | Session | 一次已建立的連線或操作工作階段。 | 會話錄影與操作紀錄可供稽核。 |
| MFA | Multi-Factor Authentication | 多因素驗證。 | 密碼加安全金鑰或其他獨立因素。 |
| PAM | Privileged Access Management | 特權存取管理。 | 堡壘機、核准及操作稽核。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| PVC | PersistentVolumeClaim | 持久卷申請；工作負載提出的儲存需求。 | 由 StorageClass 或既有 PV 提供。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 集中管理運維存取與工作階段。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

JumpServer 作為 PAM/堡壘機，統一資產、身份、授權與連線稽核。不是把所有內網直接暴露到 Internet。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Engineer"]
  N1["SSO / MFA"]
  N2["JumpServer"]
  N3["Authorized assets"]
  N4["Audit"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依 JumpServer 官方安裝文件選對應 release 與部署包，審閱系統需求、DB/Redis、TLS、初始管理帳號與 storage。僅在隔離 Lab 執行安裝。

### 操作指令／查詢範例

```bash
docker ps
docker compose ps
# 依所用官方部署包查看容器健康與服務日誌
```

## 4. 怎麼知道成功？

新增一台測試 VM，建立低權限使用者、資產授權，驗證允許/拒絕與會話紀錄。

## 5. Kubernetes／容器部署方法

依官方支援部署方案與版本選擇容器或 Kubernetes；不要把多元件服務簡化成單一容器。配置 DB/cache/PVC/secret。

## 6. 維護、調校與排障

定期權限 review、MFA、短效認證、session retention、備份還原、憑證與升級；保護審計資料。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.jumpserver.org/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
