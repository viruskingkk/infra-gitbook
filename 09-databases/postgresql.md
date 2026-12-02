# PostgreSQL：安裝、SQL、備份與調校

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| WAL | Write-Ahead Log | 預寫式日誌；先記錄變更再更新資料頁等結構。 | PostgreSQL 恢復及 streaming replication；SQLite 也有自己的 WAL。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| EXPLAIN | EXPLAIN | 顯示查詢執行計畫的 SQL 指令。 | EXPLAIN ANALYZE 可能真的執行查詢。 |
| autovacuum | Autovacuum | PostgreSQL 自動清理及統計維護機制。 | 不宜無條件停用。 |
| Cache | Cache | 快取；保存可快速讀取的資料副本。 | 降低 DB 讀取負擔，需設計失效。 |
| ACID | Atomicity, Consistency, Isolation, Durability | 交易的原子性、一致性、隔離性、耐久性。 | 付款更新要符合交易條件。 |
| MVCC | Multi-Version Concurrency Control | 多版本並行控制；用資料版本支援並行交易。 | 讀取與寫入的可見性依隔離等級。 |
| Index | Database index | 索引；加快特定查詢的資料結構。 | 同時增加寫入與儲存成本。 |
| CDC | Change Data Capture | 變更資料擷取；把來源資料變更傳至下游。 | TiCDC 同步至分析或其他 DB。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| RAM | Random Access Memory | 隨機存取記憶體；執行中的程式與資料暫存。 | 不足時可能觸發 OOM。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 關聯式交易、WAL、主從與邏輯複寫。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

PostgreSQL 支援 ACID、MVCC、SQL、索引及 WAL。主從複寫可為非同步或同步，需依一致性與延遲選擇。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client"]
  N1["PostgreSQL"]
  N2["WAL"]
  N3["Replica"]
  N4["Backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方連結的 PostgreSQL Compose Lab（localhost、密碼由環境變數提供）。執行 docker compose up -d 後用 psql 連線。

**完整可複製練習配置：** [開啟 Lab](../19-labs/postgresql.md)。

### 操作指令／查詢範例

```bash
docker compose exec db psql -U lab -d lab -c 'SELECT version();'
docker compose exec db psql -U lab -d lab -c 'SELECT datname, numbackends FROM pg_stat_database;'
docker compose exec -T db pg_dump -U lab -d lab -Fc > lab.dump
```

## 4. 怎麼知道成功？

另建空白測試 DB 使用 pg_restore 驗證，檢查資料行數與業務條件。

## 5. Kubernetes／容器部署方法

使用 CloudNativePG 等適用 Operator 管理 replication/backup，依對應版本安裝文件。不要把 PostgreSQL Deployment replicas 設為多副本當成 HA。

## 6. 維護、調校與排障

觀察 pg_stat_activity、locks、autovacuum、WAL、replication lag；shared_buffers、work_mem、max_connections 依 workload 與 RAM 設定。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.postgresql.org/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 進階實作：原生安裝、SQL、設定檔與慢查詢

### 安裝及部署方式選擇

| 方式 | 用途 | 注意 |
|---|---|---|
| Linux package | VM / 地端 | OS repository 版本不一定為 16 |
| Docker Compose | 隔離練習 | volume、密碼及版本 |
| Kubernetes Operator | 受管理的 stateful 拓撲 | CRD、PVC、backup、failover |
| Managed DB | 雲端平台 | 供應商限制、費用及版本 |

Ubuntu/Debian Lab 可用套件庫安裝 PostgreSQL；若需要指定 16，依官方 PGDG 文件與 OS 支援版本。安裝後先限制 listen、pg_hba 及防火牆，再新增應用帳號。不要開 trust 或對 0.0.0.0/0 放行。

```bash
sudo apt-get update
sudo apt-get install -y postgresql postgresql-client
sudo -u postgres psql -c 'SELECT version();'
sudo -u postgres psql -c 'SHOW config_file;'
sudo -u postgres psql -c 'SHOW hba_file;'
sudo -u postgres psql -c 'SHOW data_directory;'
```

原生安裝與 Docker 是替代方案，避免同時占用 5432。以下 SQL 只在 [PostgreSQL Compose Lab](../19-labs/postgresql.md) 的空白測試 DB 執行，使用獨立表名。

```sql
CREATE TABLE handbook_orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  amount numeric(10,2) NOT NULL
);
INSERT INTO handbook_orders(customer_id, amount)
SELECT n % 1000, 100.00 FROM generate_series(1, 100000) AS n;
ANALYZE handbook_orders;
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, amount FROM handbook_orders WHERE customer_id = 42;
CREATE INDEX handbook_orders_customer_idx ON handbook_orders(customer_id);
ANALYZE handbook_orders;
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, amount FROM handbook_orders WHERE customer_id = 42;
```

比較 Seq Scan / Index Scan / Bitmap Scan、actual rows、execution time、buffers；是否使用索引取決於資料分布與 planner。不要捏造速度提升比例。EXPLAIN ANALYZE 會執行查詢，正式需評估風險。

### 關鍵配置

| 設定 | 用途 | 風險 |
|---|---|---|
| shared_buffers | DB shared cache | 過高影響 OS cache |
| work_mem | 每個 sort/hash 等操作可用記憶體 | 多 session、多 operator 放大 |
| max_connections | 連線上限 | 過多可能加劇記憶體、排程 |
| wal_level | WAL 資訊等級 | 影響 replication/CDC 與容量 |
| autovacuum | 清理 dead tuples / 統計維護 | 關閉可能導致 bloat 或 wraparound 風險 |

```sql
SELECT name,setting,unit,context,pending_restart
FROM pg_settings
WHERE name IN ('shared_buffers','work_mem','max_connections','wal_level','autovacuum');
SELECT state,wait_event_type,count(*) FROM pg_stat_activity
GROUP BY state,wait_event_type;
SELECT pid,pg_blocking_pids(pid) AS blockers
FROM pg_stat_activity WHERE cardinality(pg_blocking_pids(pid)) > 0;
```

設定變更先核對 context 與 pending_restart，避免無核准 restart。連線飽和需觀察 pool 與長交易，不能只調 max_connections。慢查詢與鎖應保存 evidence；不任意終止 transaction。

**備份與 HA 實作：** [雙節點 WAL replication](../27-ha-labs/postgresql-replication.md)、[pg_dump/restore](../27-ha-labs/postgresql-restore.md)、[HA 調校](../24-data-ha/postgresql-ha.md)。參考：[EXPLAIN](https://www.postgresql.org/docs/16/sql-explain.html) · [Monitoring](https://www.postgresql.org/docs/16/monitoring-stats.html)。本次未實際啟動 DB，查詢計畫為觀察項非實測。
