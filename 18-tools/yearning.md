# Yearning：SQL 審核、工單與受控變更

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
