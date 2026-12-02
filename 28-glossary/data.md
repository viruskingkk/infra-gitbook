# 資料庫、NoSQL 與儲存引擎｜名詞解說

每項保留英文常用名稱，提供中文白話解釋與實務例子。縮寫可能在不同產品有不同意思，請按文章語境閱讀。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 實際例子或注意事項 |
| --- | --- | --- | --- |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| OLTP | Online Transaction Processing | 線上交易處理；偏大量短交易及一致性。 | 訂單、付款。 |
| OLAP | Online Analytical Processing | 線上分析處理；偏大量資料掃描與聚合。 | 報表及日誌分析。 |
| ACID | Atomicity, Consistency, Isolation, Durability | 交易的原子性、一致性、隔離性、耐久性。 | 付款更新要符合交易條件。 |
| MVCC | Multi-Version Concurrency Control | 多版本並行控制；用資料版本支援並行交易。 | 讀取與寫入的可見性依隔離等級。 |
| Index | Database index | 索引；加快特定查詢的資料結構。 | 同時增加寫入與儲存成本。 |
| EXPLAIN | EXPLAIN | 顯示查詢執行計畫的 SQL 指令。 | EXPLAIN ANALYZE 可能真的執行查詢。 |
| Lock | Lock | 鎖；協調對共享資料的並行存取。 | 長交易可能阻塞其他查詢。 |
| Connection pool | Connection pool | 連線池；重用既有 DB/服務連線。 | 減少重複建立連線成本。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| Primary | Primary | 主節點；依拓撲通常承擔主要寫入。 | 需防止雙 writer。 |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| Standby | Standby | 備援節點；可準備接替主節點。 | 提升前需確認資料及 fencing。 |
| WAL | Write-Ahead Log | 預寫式日誌；先記錄變更再更新資料頁等結構。 | PostgreSQL 恢復及 streaming replication；SQLite 也有自己的 WAL。 |
| PITR | Point-in-Time Recovery | 時間點還原；利用備份及變更日誌回復至指定時間。 | 需要完整且相容的備份與日誌。 |
| LSN | Log Sequence Number | 日誌序列位置；PostgreSQL WAL 用於追蹤變更位置。 | 計算複寫落後位元組。 |
| Replication Slot | Replication slot | PostgreSQL 保留複寫所需 WAL 等資訊的機制。 | 落後 slot 可能造成磁碟膨脹。 |
| autovacuum | Autovacuum | PostgreSQL 自動清理及統計維護機制。 | 不宜無條件停用。 |
| Binlog | Binary log | MySQL 二進位變更日誌。 | 複寫與 PITR。 |
| GTID | Global Transaction Identifier | MySQL 全域交易識別碼。 | 辨識已執行交易，仍需一致性驗證。 |
| InnoDB | InnoDB | MySQL 常用交易型儲存引擎。 | 支援交易、索引及 MVCC。 |
| Buffer pool | Buffer pool | 儲存引擎用來快取資料頁等內容的記憶體區。 | InnoDB 調校需考量整機 RAM。 |
| CDC | Change Data Capture | 變更資料擷取；把來源資料變更傳至下游。 | TiCDC 同步至分析或其他 DB。 |
| TiKV | TiKV | TiDB 的分散式交易型鍵值儲存元件。 | 以 Region 及 Raft 維護資料。 |
| PD | Placement Driver | TiDB 叢集中的中繼資料及排程元件。 | 管理 Region 分布等。 |
| TiCDC | TiDB Change Data Capture | TiDB 的 CDC 元件。 | 觀察 checkpoint 與下游延遲。 |
| Raft | Raft consensus algorithm | 分散式共識演算法；以 leader、投票與日誌複製維持一致性。 | TiKV、etcd 等使用相關實作。 |
| Shard | Shard | 分片；將資料按規則分散至不同節點或分區。 | 與同資料的 replica 不同。 |
| Sharding | Sharding | 資料分片；將不同資料分散至多個儲存單位。 | 擴展容量與吞吐，增加跨分片複雜度。 |
| MergeTree | MergeTree | ClickHouse 儲存引擎家族；以資料 part 合併等機制支援分析。 | ORDER BY 決定排序鍵。 |
| Keeper | ClickHouse Keeper | ClickHouse 的分散式協調服務。 | 協調複寫及中繼資訊，不是全部表資料。 |
| Compaction | Compaction | 整理及合併儲存資料的過程。 | Doris/LSM 類系統降低碎片等成本。 |
| FE | Frontend | Apache Doris 中負責元資料、查詢規劃及協調的元件。 | 此處不是一般網站前端。 |
| BE | Backend | Apache Doris 傳統部署中負責執行及儲存資料的元件。 | 存算分離架構需依版本區分。 |
| MPP | Massively Parallel Processing | 大規模平行處理；多節點分工執行查詢。 | Doris 分散式分析。 |
| Tablet | Tablet | 分散式資料庫的資料分片儲存單位，定義依產品。 | Doris tablet 健康與副本。 |
| NoSQL | Not only SQL | 非傳統關聯式資料庫的廣義類別。 | Redis、MongoDB；並非都不支援查詢語言。 |
| Cache | Cache | 快取；保存可快速讀取的資料副本。 | 降低 DB 讀取負擔，需設計失效。 |
| Cache Aside | Cache Aside | 旁路快取；應用先查快取，miss 再讀來源並回填。 | 資料更新要處理 invalidation。 |
| Eviction | Eviction | 快取淘汰；達記憶體條件時移除部分 key。 | allkeys-lru 適合特定純快取情境。 |
| LRU | Least Recently Used | 最近最少使用淘汰策略。 | Redis 使用近似 LRU。 |
| LFU | Least Frequently Used | 最少頻率使用淘汰策略。 | 保留較常存取的 key。 |
| RDB | Redis Database snapshot | Redis 快照持久化格式。 | 與 AOF 的耐久與成本取捨不同。 |
| AOF | Append Only File | 追加式檔案；Redis/Valkey 記錄寫入操作的持久化方式。 | fsync 策略影響資料耐久性。 |
| Sentinel | Redis Sentinel | Redis 非 Cluster 拓撲的監控、發現及故障切換機制。 | 與分片 Cluster 不同。 |
| Cluster | Cluster | 叢集；多節點共同提供服務，具體語意依產品。 | Redis Cluster 可分片；K8s cluster 是容器管理平台。 |
| BSON | Binary JSON | MongoDB 使用的二進位文件表示格式。 | 支援比一般 JSON 更多資料型別。 |
| Oplog | Operations log | MongoDB Replica Set 的變更操作日誌。 | oplog window 太短可能需 initial sync。 |
| Replica Set | Replica Set | MongoDB 的複寫成員組合。 | 選舉 primary，非資料分片本身。 |
| Write Concern | Write concern | MongoDB 寫入確認要求。 | majority 等設定影響耐久與延遲。 |
| Checkpoint | Checkpoint | 檢查點；記錄可恢復或處理進度，依產品而異。 | SQLite WAL checkpoint 與 TiCDC checkpoint 不同。 |
| Schema | Database schema | 資料庫結構；表、欄位、索引等定義。 | 版本發布需驗證 schema 相容性。 |
| Migration | Database migration | 資料庫結構或資料的受控變更。 | Flyway 管理版本及歷史。 |
| Idempotency | Idempotency | 冪等性；相同操作重複執行不造成額外不當效果。 | 同一付款事件不應重複扣款。 |

[回到技術名詞索引](README.md)
