# Flyway：Database Migration、版本與 Schema History

> **學習目標：** 資料庫版本控制。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Flyway 依命名及版本順序套用 migration；已執行 versioned migration 不應任意改內容。DDL 是否可交易取決於 DB。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Git SQL migrations"]
  N1["Flyway"]
  N2["Database"]
  N3["Schema history"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依 Redgate 官方 CLI/Docker 文件選支援版本；建立空白測試 DB 與 sql/V1__create_demo.sql，透過受控配置提供 JDBC URL 及身份。

### 操作指令／查詢範例

```bash
flyway info
flyway validate
# 確認為空白 Lab DB 且完成核准後：flyway migrate
```

## 4. 怎麼知道成功？

確認 schema history、table、migration checksum；先在測試 DB 驗證。不要任意使用 repair/clean。

## 5. Kubernetes／容器部署方法

可用受控 Kubernetes Job 或 pipeline 在應用部署前執行；確保單一 migration owner、secret 與 schema 相容性。

## 6. 維護、調校與排障

採 expand/contract、backup、鎖定與 timeout、版本審核；migration 失敗時先辨識是否部分套用。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://documentation.red-gate.com/flyway)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
