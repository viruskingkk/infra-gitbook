# MongoDB：Document、索引、Replica Set 與備份

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| Replica Set | Replica Set | MongoDB 的複寫成員組合。 | 選舉 primary，非資料分片本身。 |
| Schema | Database schema | 資料庫結構；表、欄位、索引等定義。 | 版本發布需驗證 schema 相容性。 |
| EXPLAIN | EXPLAIN | 顯示查詢執行計畫的 SQL 指令。 | EXPLAIN ANALYZE 可能真的執行查詢。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| Cache | Cache | 快取；保存可快速讀取的資料副本。 | 降低 DB 讀取負擔，需設計失效。 |
| BSON | Binary JSON | MongoDB 使用的二進位文件表示格式。 | 支援比一般 JSON 更多資料型別。 |
| Oplog | Operations log | MongoDB Replica Set 的變更操作日誌。 | oplog window 太短可能需 initial sync。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
