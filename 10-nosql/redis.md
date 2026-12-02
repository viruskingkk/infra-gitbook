# Redis：Cache、TTL、Persistence 與 HA

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Cache | Cache | 快取；保存可快速讀取的資料副本。 | 降低 DB 讀取負擔，需設計失效。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| AOF | Append Only File | 追加式檔案；Redis/Valkey 記錄寫入操作的持久化方式。 | fsync 策略影響資料耐久性。 |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| Cache Aside | Cache Aside | 旁路快取；應用先查快取，miss 再讀來源並回填。 | 資料更新要處理 invalidation。 |
| Eviction | Eviction | 快取淘汰；達記憶體條件時移除部分 key。 | allkeys-lru 適合特定純快取情境。 |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| RDB | Redis Database snapshot | Redis 快照持久化格式。 | 與 AOF 的耐久與成本取捨不同。 |
| Sentinel | Redis Sentinel | Redis 非 Cluster 拓撲的監控、發現及故障切換機制。 | 與分片 Cluster 不同。 |
| Cluster | Cluster | 叢集；多節點共同提供服務，具體語意依產品。 | Redis Cluster 可分片；K8s cluster 是容器管理平台。 |
| CPU | Central Processing Unit | 中央處理器；執行程式指令。 | 高 CPU 需找出實際程序。 |
| Snapshot | Snapshot | 快照；保存某時間點的資料或資源狀態。 | 與來源同故障域的快照不一定是獨立備份。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 快速 Key-Value、Cache、Session 與資料結構。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Redis 支援 string、hash、list、set、sorted set 等。Cache 與持久化用途不同，eviction、TTL、資料耐久性必須先定義。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Application"]
  N1["Redis"]
  N2["RDB / AOF"]
  N3["Replica"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 Redis Compose Lab，密碼由 LAB_PASSWORD 注入。不要公開 6379。

**完整可複製練習配置：** [開啟 Lab](../19-labs/redis.md)。

### 操作指令／查詢範例

```bash
docker compose exec cache redis-cli --askpass
# 登入後： PING / SET demo hello EX 60 / GET demo / TTL demo / INFO memory
```

## 4. 怎麼知道成功？

確認 PONG、資料可讀、TTL 遞減；檢查 persistence 及復原。

## 5. Kubernetes／容器部署方法

使用維護中的 Redis Operator/chart 或託管服務，配置 ACL/TLS、PVC、replication 及 Sentinel/Cluster 模式（按需求）。

## 6. 維護、調校與排障

觀察 used_memory、maxmemory、evicted_keys、latency、replication lag、AOF rewrite；正式避免 KEYS *，改用 SCAN 分批。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://redis.io/docs/latest/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 實作：TTL、Cache Aside、記憶體策略與故障排查

```mermaid
flowchart LR
 A["Application"] --> C{"Cache hit?"}
 C -->|Yes| R["Return"]
 C -->|No| D["Read source DB"]
 D --> W["Populate cache with TTL"]
 W --> R
```

Cache Aside 先查 cache，miss 再查 DB 並回填。資料更新需設計 invalidation、TTL 與競爭；不能假設 cache 和 DB 自動一致。Cache stampede 可透過 jitter、請求合併及受控鎖等方法降低，不應將無限 retry 壓向 DB。

### Redis CLI 練習

先完成 [Redis Compose Lab](../19-labs/redis.md)，進入 redis-cli --askpass，以下為互動命令：

```text
PING
SET handbook:order:42 '{"status":"PAID"}' EX 120
GET handbook:order:42
TTL handbook:order:42
HSET handbook:profile:1 name Albert role engineer
HGETALL handbook:profile:1
SCAN 0 MATCH handbook:* COUNT 100
INFO memory
INFO stats
INFO persistence
INFO replication
```

TTL 回傳 -1 代表 key 無到期時間，-2 代表不存在。SCAN cursor 需持續至 0；COUNT 是提示，不保證每次固定筆數。SCAN 不是 snapshot，需容許重複或變動。

### 配置選擇

| maxmemory-policy | 取捨 |
|---|---|
| noeviction | 滿時部分寫入失敗；重要資料仍需容量/錯誤處理 |
| allkeys-lru / lfu | 可淘汰任何 key，適合純 cache |
| volatile-lru / ttl | 只淘汰帶 TTL 的適用 key，需確保有候選 |

maxmemory 不代表容器或主機全部 RSS 上限；需預留 replication buffer、allocator、AOF rewrite/fork 等額外記憶體。RDB 為快照；AOF 記錄寫入操作，fsync 策略影響耐久性與效能；持久化不等同獨立備份。

### 問題排查

| 現象 | 優先證據 |
|---|---|
| Hit rate 下降 | keyspace_hits/misses 的區間差值、TTL、部署變更 |
| Evictions 增加 | used_memory、maxmemory、policy、工作集 |
| 延遲上升 | SLOWLOG（含可能敏感資料）、LATENCY、CPU、big key、網路 |
| Replica 斷線 | INFO replication、link status、backlog、網路 |
| AOF rewrite 異常 | INFO persistence、disk space、fork memory |

不使用 KEYS *、FLUSHALL 或無限大批次命令在正式環境排查。管理帳號與應用 ACL 分離，禁止外部直接連 6379。HA 參考 [雙節點 replication](../27-ha-labs/redis-replication.md)、[Redis/Valkey HA](../24-data-ha/redis-valkey-ha.md)、[官方 eviction](https://redis.io/docs/latest/reference/eviction/)。

練習：讓測試 key 自然過期、再驗證 miss；記錄 hit/miss 差值。此次未啟動 Redis。
