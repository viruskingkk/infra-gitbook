# MySQL：InnoDB、SQL、Replication 與維護

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| InnoDB | InnoDB | MySQL 常用交易型儲存引擎。 | 支援交易、索引及 MVCC。 |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| EXPLAIN | EXPLAIN | 顯示查詢執行計畫的 SQL 指令。 | EXPLAIN ANALYZE 可能真的執行查詢。 |
| Binlog | Binary log | MySQL 二進位變更日誌。 | 複寫與 PITR。 |
| PITR | Point-in-Time Recovery | 時間點還原；利用備份及變更日誌回復至指定時間。 | 需要完整且相容的備份與日誌。 |
| GTID | Global Transaction Identifier | MySQL 全域交易識別碼。 | 辨識已執行交易，仍需一致性驗證。 |
| Rollback | Rollback | 回滾；將版本或配置回到已知可用狀態。 | 應用回滾不等於資料庫回復。 |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| OLTP | Online Transaction Processing | 線上交易處理；偏大量短交易及一致性。 | 訂單、付款。 |
| MVCC | Multi-Version Concurrency Control | 多版本並行控制；用資料版本支援並行交易。 | 讀取與寫入的可見性依隔離等級。 |
| Buffer pool | Buffer pool | 儲存引擎用來快取資料頁等內容的記憶體區。 | InnoDB 調校需考量整機 RAM。 |
| Cluster | Cluster | 叢集；多節點共同提供服務，具體語意依產品。 | Redis Cluster 可分片；K8s cluster 是容器管理平台。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 常見 OLTP 交易與主從同步。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

InnoDB 支援交易與 MVCC；binlog 支援複寫與時間點還原。read replica 可能有延遲，不能保證讀到剛寫入的資料。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["InnoDB"]
  N2["Binlog"]
  N3["Replica"]
  N4["Backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 MySQL Compose Lab。設定 LAB_PASSWORD，再用 compose 啟動；登入時使用 -p 提示輸入，不把密碼放命令列。

**完整可複製練習配置：** [開啟 Lab](../19-labs/mysql.md)。

### 操作指令／查詢範例

```bash
docker compose exec db mysql -ulab -p lab
docker compose exec db mysql -uroot -p -e 'SHOW GLOBAL STATUS LIKE "Threads_connected";'
```

## 4. 怎麼知道成功？

登入後 SELECT VERSION();；MySQL 8.x 複寫環境可用 SHOW REPLICA STATUS 檢查狀態。Lab 無複寫時不會有 replica 資訊。

## 5. Kubernetes／容器部署方法

評估官方 MySQL Operator/InnoDB Cluster 或託管服務；PVC、備份、寫入路由與 failover 需實際驗證。

## 6. 維護、調校與排障

用 EXPLAIN、slow query log、performance_schema；innodb_buffer_pool_size、max_connections、binlog retention 依資源與 PITR 需求調整。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://dev.mysql.com/doc/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 實戰：InnoDB、索引、交易、配置與備份

### 建置環境

選擇 OS 支援的 MySQL 官方 repository 或 [MySQL 8.4 Compose Lab](../19-labs/mysql.md)，不要假設 OS 的 mysql 套件一定是 MySQL 8.4（也可能為其他版本或 MariaDB）。先確認 server version、資料目錄、port、TLS、身份與持久化。

```sql
SELECT VERSION();
SHOW VARIABLES WHERE Variable_name IN
('port','datadir','innodb_buffer_pool_size','max_connections','slow_query_log','long_query_time','gtid_mode','log_bin');
SHOW GLOBAL STATUS LIKE 'Threads_connected';
SHOW GLOBAL STATUS LIKE 'Threads_running';
```

### 索引練習（空白 Lab DB）

```sql
CREATE TABLE handbook_orders (
 id bigint AUTO_INCREMENT PRIMARY KEY,
 customer_id int NOT NULL,
 status varchar(16) NOT NULL,
 created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
INSERT INTO handbook_orders(customer_id,status) VALUES
(42,'PAID'),(43,'NEW'),(42,'NEW'),(44,'PAID');
EXPLAIN SELECT id FROM handbook_orders WHERE customer_id=42 AND status='PAID';
CREATE INDEX ix_customer_status ON handbook_orders(customer_id,status);
EXPLAIN SELECT id FROM handbook_orders WHERE customer_id=42 AND status='PAID';
```

四筆資料可能仍採全表掃描，因為全表成本較低。讀懂 key、type、rows、Extra，不強迫 planner 使用索引。用可控合成資料擴充後再比較。交易使用 START TRANSACTION / COMMIT / ROLLBACK，DDL 有隱式提交限制，不能假設所有 DDL 可 rollback。

### 日常故障定位

| 症狀 | 檢查 | 不建議 |
|---|---|---|
| 連線過多 | Threads_connected/running、pool、長查詢 | 無限調高 max_connections |
| 鎖等待 | performance_schema.data_lock_waits、InnoDB status | 隨意 kill 所有 session |
| 慢查詢 | EXPLAIN、slow log、buffer / IO | 所有欄位都建索引 |
| Replica lag | SHOW REPLICA STATUS、GTID、IO/SQL thread | 盲目跳過 replication error |
| Disk 成長 | binlog、table、undo、backup retention | 直接刪 MySQL data files |

```sql
SHOW ENGINE INNODB STATUS\G
SELECT * FROM performance_schema.data_lock_waits;
SHOW VARIABLES LIKE 'slow_query_log%';
SHOW VARIABLES LIKE 'long_query_time';
```

完整 query log 可能含個資及密碼，需審查與保留政策。慢日誌在核准環境依負載設定，持續監控磁碟。Buffer pool 大小由工作集、主機其他程序及實測決定。

### 邏輯備份流程

對 InnoDB 測試表可用 mysqldump --single-transaction；不涵蓋所有非交易表與同時 DDL 的一致性。使用已核准的 client option file（權限 0600）或安全憑證方式，不將密碼寫在命令列。

```bash
umask 077
mysqldump --defaults-extra-file=/path/to/lab-client.cnf \
  --single-transaction --no-tablespaces --set-gtid-purged=OFF lab > lab.sql
# 先建立獨立空白 restore_lab 資料庫，再以核准身份還原
mysql --defaults-extra-file=/path/to/lab-client.cnf restore_lab < lab.sql
```

替換路徑、連線與身份；需確認 dump 指令成功（exit code），再核對筆數、業務資料及還原時間。GTID/PITR、roles、routines、events 依需求另行處理。參考：[mysqldump](https://dev.mysql.com/doc/refman/8.4/en/mysqldump.html) · [EXPLAIN](https://dev.mysql.com/doc/refman/8.4/en/using-explain.html) · [MySQL HA](../24-data-ha/mysql-ha.md)。尚未實機驗證。
