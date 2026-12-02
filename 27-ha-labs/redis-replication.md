# Redis：雙節點 Replication 與手動切換 Lab

這是 Redis 單一 primary/replica 的隔離練習，不含 Sentinel、Cluster、TLS 或自動 failover。兩個容器共用一台 Docker host，無跨機器 HA。無外部 port。

```mermaid
flowchart LR
  A["Lab writer"] --> P["Redis primary"]
  P -->|Async replication| S["Redis replica"]
  P --> V1["AOF volume"]
  S --> V2["AOF volume"]
```

## 1. Compose 設定

在獨立目錄取得 [compose.yaml](https://github.com/viruskingkk/infra-gitbook/blob/main/27-ha-labs/redis/compose.yaml)，或複製下列內容。版本為示例系列，請核對 image availability 及 patch。

```yaml
services:
  primary:
    image: redis:7.4-alpine
    environment:
      LAB_PASSWORD: ${LAB_PASSWORD:?Set LAB_PASSWORD}
    command: ["sh", "-c", "exec redis-server --requirepass \"$$LAB_PASSWORD\" --appendonly yes"]
    volumes:
      - primary-data:/data
    networks: [lab]
    healthcheck:
      test: ["CMD-SHELL", "REDISCLI_AUTH=\"$$LAB_PASSWORD\" redis-cli ping | grep -qx PONG"]
      interval: 3s
      timeout: 3s
      retries: 20
  replica:
    image: redis:7.4-alpine
    environment:
      LAB_PASSWORD: ${LAB_PASSWORD:?Set LAB_PASSWORD}
    command: ["sh", "-c", "exec redis-server --requirepass \"$$LAB_PASSWORD\" --masterauth \"$$LAB_PASSWORD\" --replicaof primary 6379 --appendonly yes"]
    volumes:
      - replica-data:/data
    networks: [lab]
    depends_on:
      primary:
        condition: service_healthy
networks:
  lab:
    internal: true
volumes:
  primary-data:
  replica-data:
```

## 2. 啟動與驗證

```bash
export LAB_PASSWORD="$(openssl rand -hex 24)"
docker compose config -q
docker compose up -d
docker compose ps
docker compose exec -T primary sh -c 'REDISCLI_AUTH="$LAB_PASSWORD" redis-cli INFO replication'
docker compose exec -T replica sh -c 'REDISCLI_AUTH="$LAB_PASSWORD" redis-cli INFO replication'
docker compose exec -T primary sh -c 'REDISCLI_AUTH="$LAB_PASSWORD" redis-cli SET lab:key hello'
docker compose exec -T replica sh -c 'REDISCLI_AUTH="$LAB_PASSWORD" redis-cli GET lab:key'
```

預期 primary role=master、replica role=slave（INFO 使用的歷史欄位名），master_link_status=up，replica 讀到 hello。非同步複寫可能需要等待。先確認連線與資料，不以容器 running 當成複寫成功。

## 3. 手動切換（只限 Lab）

停止測試寫入，確認 replica 已追上，再停止 primary；提升 replica。

```bash
docker compose stop primary
docker compose exec -T replica sh -c 'REDISCLI_AUTH="$LAB_PASSWORD" redis-cli REPLICAOF NO ONE'
docker compose exec -T replica sh -c 'REDISCLI_AUTH="$LAB_PASSWORD" redis-cli ROLE'
docker compose exec -T replica sh -c 'REDISCLI_AUTH="$LAB_PASSWORD" redis-cli SET lab:after promoted'
```

預期新 primary 可接受寫入。不要直接重新啟動舊 primary，也不要假設 replica 的啟動參數已被永久修改；本練習不包含角色持久化或重新加入。完成後停止整個 Lab。只有確定不保留資料時，才在此專案目錄使用 docker compose down -v。

## 4. 維護與正式環境差異

- 非同步複寫存在資料遺失可能；Sentinel 自動選主及 Cluster 分片需獨立架構與測試。
- 使用 INFO replication/memory/persistence 觀察 lag、backlog、eviction、AOF 狀態。不要用 FLUSHALL 排障。
- 本 Lab 的密碼經環境變數與程序參數傳遞，具 Docker host 管理權者可能讀取；正式使用受控 secret、ACL、TLS、網路隔離與獨立故障域。
- Valkey 概念相近，但需依對應 image/CLI、版本與功能相容性獨立驗證。

**驗證狀態：** 配置與驗收步驟已建立，未在本次工作實機運行。

參考：[Redis replication](https://redis.io/docs/latest/operate/oss_and_stack/management/replication/) · [Sentinel](https://redis.io/docs/latest/operate/oss_and_stack/management/sentinel/) · [進階 HA](../24-data-ha/redis-valkey-ha.md)。
