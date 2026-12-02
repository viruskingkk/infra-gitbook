# MongoDB：Document、索引、Replica Set 與備份

> **學習目標：** JSON 類文件型資料、索引與聚合。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

MongoDB 以 BSON 文件與 collection 組織資料；靈活 schema 仍需應用端與 schema validation 控制。Replica Set 提供複寫及選主。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["MongoDB"]
  N2["Oplog"]
  N3["Replica Set"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 MongoDB Compose Lab。以管理帳號登入後建立最小權限 app user；不要直接讓應用使用 root。

**完整可複製練習配置：** [開啟 Lab](../19-labs/mongodb.md)。

### 操作指令／查詢範例

```bash
docker compose exec db mongosh --username labadmin --authenticationDatabase admin --password
# db.runCommand({ping:1})
# use lab
# db.demo.insertOne({name:'hello'})
# db.demo.find({name:'hello'})
```

## 4. 怎麼知道成功？

ping ok、讀寫驗證；單機未配置 Replica Set 不會有 rs.status 結果。

## 5. Kubernetes／容器部署方法

採官方 MongoDB Kubernetes Operator 或相容方案，配置 Replica Set 成員、PVC、認證、TLS、備份；依 edition/license 評估。

## 6. 維護、調校與排障

以 explain('executionStats')、慢查詢、WiredTiger cache、oplog window、replication lag 評估。索引過多會增加寫入成本。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.mongodb.com/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
