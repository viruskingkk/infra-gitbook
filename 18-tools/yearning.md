# Yearning：SQL 審核、工單與受控變更

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Yearning | Yearning | SQL 審核、工單及受控執行工具，支援範圍依版本。 | 開發提交 SQL，核准後執行。 |
| DDL | Data Definition Language | 定義或變更資料庫結構的 SQL 類別。 | CREATE TABLE、ALTER TABLE。 |
| DBA | Database Administrator | 資料庫管理員；負責權限、備份、效能及受控資料變更。 | 審核高風險 SQL。 |
| Audit | Audit | 稽核；記錄並查核誰在何時做了什麼。 | 審核正式環境部署紀錄。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| SSO | Single Sign-On | 單一登入；以共用身分系統登入支援的應用。 | 企業 IdP 整合。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Docker Compose | Docker Compose | 以 YAML 描述單機多容器服務。 | Web、DB 與 network 一起啟動。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 資料庫 SQL Review、Approval、Audit。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Yearning 為 SQL 審核與治理工具。不同 release 支援的 DB 與審核功能不同，應依專案官方文件確認（常見為 MySQL）。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["RD SQL request"]
  N1["Review / Policy"]
  N2["DBA approval"]
  N3["Execute"]
  N4["Audit"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

從 Yearning 官方 repo 取得所選 release 的 Docker Compose/初始化指引，準備相容 DB、密碼、secret 與內網服務；不照抄舊版初始化指令。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose logs --tail 50
```

## 4. 怎麼知道成功？

連接測試 DB，建立唯讀查詢工單及測試 DDL 工單，確認審核、拒絕、執行及 audit。

## 5. Kubernetes／容器部署方法

如需 K8s，採該 release 支援部署方式；規劃應用、metadata DB、secret、持久化與 SSO，先驗證。

## 6. 維護、調校與排障

分離申請、審核、執行權；禁止任意高權限 DB account，審查 SQL impact、備份、回滾及稽核保留。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://yearning.io/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
