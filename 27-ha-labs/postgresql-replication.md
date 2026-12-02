# PostgreSQL 16：雙節點 Streaming Replication 完整 Lab

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| Primary | Primary | 主節點；依拓撲通常承擔主要寫入。 | 需防止雙 writer。 |
| Replica | Replica | 複本；從其他節點複寫資料。 | 可能有 lag，不能假設立即一致。 |
| Standby | Standby | 備援節點；可準備接替主節點。 | 提升前需確認資料及 fencing。 |
| Fencing | Fencing | 隔離故障或舊主節點，防止其繼續寫入。 | DB 選主時避免雙主寫入。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| WAL | Write-Ahead Log | 預寫式日誌；先記錄變更再更新資料頁等結構。 | PostgreSQL 恢復及 streaming replication；SQLite 也有自己的 WAL。 |
| PITR | Point-in-Time Recovery | 時間點還原；利用備份及變更日誌回復至指定時間。 | 需要完整且相容的備份與日誌。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


**用途：** 學習 primary、standby、WAL 與手動 failover，不是正式 HA。兩個容器位於同一 Docker host，因此沒有實體故障域冗餘；沒有 automatic failover、PITR archive、TLS 或 production fencing。無對外發布 port。

```mermaid
flowchart LR
  A["psql test writer"] --> P["Primary"]
  P -->|WAL streaming| S["Standby"]
  S --> R["Read-only query"]
  P --> V1["Primary volume"]
  S --> V2["Standby volume"]
```

## 1. 取得檔案

從 [GitHub Lab 資料夾](https://github.com/viruskingkk/infra-gitbook/tree/main/27-ha-labs/postgresql) 取得 compose.yaml、init-primary.sh、start-replica.sh，放在獨立空白資料夾。亦可複製下列三個檔案。使用 Linux/Bash、Docker Engine 與 Compose plugin；確認 postgres:16 image 支援自己的平台並更新安全 patch。

### compose.yaml

```yaml
services:
  primary:
    image: postgres:16
    environment:
      POSTGRES_USER: lab
      POSTGRES_PASSWORD: ${LAB_PASSWORD:?Set LAB_PASSWORD}
      POSTGRES_DB: lab
      REPLICATION_PASSWORD: ${REPLICATION_PASSWORD:?Set REPLICATION_PASSWORD}
    command: ["postgres", "-c", "wal_level=replica", "-c", "max_wal_senders=10", "-c", "wal_keep_size=128MB"]
    volumes:
      - primary-data:/var/lib/postgresql/data
      - ./init-primary.sh:/docker-entrypoint-initdb.d/10-replication.sh:ro
    networks: [lab]
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -h 127.0.0.1 -U lab -d lab"]
      interval: 3s
      timeout: 3s
      retries: 30
  replica:
    image: postgres:16
    environment:
      PGDATA: /var/lib/postgresql/data
      REPLICATION_PASSWORD: ${REPLICATION_PASSWORD:?Set REPLICATION_PASSWORD}
    entrypoint: ["bash", "/scripts/start-replica.sh"]
    volumes:
      - replica-data:/var/lib/postgresql/data
      - ./start-replica.sh:/scripts/start-replica.sh:ro
    networks: [lab]
    depends_on:
      primary:
        condition: service_healthy
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -h 127.0.0.1 -U lab -d lab"]
      interval: 3s
      timeout: 3s
      retries: 30
networks:
  lab:
    internal: true
volumes:
  primary-data:
  replica-data:
```

### init-primary.sh

```bash
#!/usr/bin/env bash
# Lab only. Use an environment-provided hex password.
(
  set -euo pipefail
  [[ "$REPLICATION_PASSWORD" =~ ^[0-9a-fA-F]{32,}$ ]] || {
    printf 'Use a random hex REPLICATION_PASSWORD (at least 32 characters).\n' >&2
    exit 1
  }
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
    -v repl_password="$REPLICATION_PASSWORD" <<'SQL'
CREATE ROLE replicator WITH REPLICATION LOGIN PASSWORD :'repl_password';
CREATE TABLE lab_events (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         message text NOT NULL);
INSERT INTO lab_events(message) VALUES ('initial lab event');
SQL
  printf '\nhost replication replicator samenet scram-sha-256\n' >> "$PGDATA/pg_hba.conf"
)
```

### start-replica.sh

```bash
#!/usr/bin/env bash
set -euo pipefail
[[ "$REPLICATION_PASSWORD" =~ ^[0-9a-fA-F]{32,}$ ]] || exit 1
install -d -m 0700 -o postgres -g postgres "$PGDATA"
passfile=/var/lib/postgresql/.pgpass
umask 077
printf 'primary:5432:replication:replicator:%s\n' "$REPLICATION_PASSWORD" > "$passfile"
chown postgres:postgres "$passfile"
chmod 0600 "$passfile"
if [[ ! -s "$PGDATA/PG_VERSION" ]]; then
  if [[ -n "$(find "$PGDATA" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    printf 'Nonempty replica PGDATA; stop and inspect, do not overwrite.\n' >&2
    exit 1
  fi
  gosu postgres pg_basebackup \
    -d "host=primary port=5432 user=replicator passfile=$passfile application_name=lab_replica connect_timeout=5" \
    -D "$PGDATA" -Fp -Xs -R -w
fi
exec gosu postgres postgres -D "$PGDATA" -c hot_standby=on -c 'listen_addresses=*'
```

## 2. 啟動與驗證

```bash
export LAB_PASSWORD="$(openssl rand -hex 24)"
export REPLICATION_PASSWORD="$(openssl rand -hex 24)"
docker compose config -q
docker compose up -d
docker compose ps
docker compose logs --tail 30 replica
docker compose exec -T primary psql -U lab -d lab -c 'SELECT pg_is_in_recovery();'
docker compose exec -T replica psql -U lab -d lab -c 'SELECT pg_is_in_recovery();'
docker compose exec -T primary psql -U lab -d lab -c "INSERT INTO lab_events(message) VALUES ('replication exercise');"
docker compose exec -T primary psql -U lab -d lab -c 'SELECT application_name,state,sync_state FROM pg_stat_replication;'
docker compose exec -T replica psql -U lab -d lab -c 'SELECT * FROM lab_events ORDER BY id;'
```

預期 primary 回傳 f、replica 回傳 t、replication state 為 streaming；非同步複寫可能需要短時間等待才看到新資料。沒有看到預期結果時，不進行切換。既有 volume 已初始化後不可只改環境變數當作密碼輪替。

## 3. 手動切換演練（選做、只限本 Lab）

先確認 standby 健康、資料已同步且所有測試寫入已停止。停止舊 primary，再提升 standby；本練習以停止單一容器模擬 fencing，不能代替企業級 fencing。

```bash
docker compose stop primary
docker compose exec -T replica gosu postgres pg_ctl -D /var/lib/postgresql/data promote -w
docker compose exec -T replica psql -U lab -d lab -c 'SELECT pg_is_in_recovery();'
docker compose exec -T replica psql -U lab -d lab -c "INSERT INTO lab_events(message) VALUES ('after promotion');"
```

預期 replica 已變為可寫（f）。**切換後不要直接啟動舊 primary 或執行 compose up 讓兩個 writer 同時上線。** 此練習不包含重新加入舊 primary；正式需由合格 DBA 依版本進行 rewind/rebuild、fencing、writer routing 與資料校驗。完成後用 docker compose down 停止本 Lab。若不保留任何測試資料，確認目錄與 project 後才使用 docker compose down -v 刪除本 Lab 的兩個資料卷並重新建置。

## 4. 排障與驗收

- replica 無法初始化：檢查 primary health、replication user、pg_hba、DNS 與 password；若 PGDATA 非空，腳本刻意停止，不自動刪除資料。
- replication lag：檢查 pg_stat_replication 與 standby replay。wal_keep_size 為有限保留，長時間中斷可能需重建 standby。
- 正式部署：使用獨立故障域、受控身份、TLS、Operator／HA controller、WAL archive、backup restore 及經核准的 failover 策略。此處的環境變數與 Lab 管理帳號不是正式 secret/IAM 模式。

**驗證狀態：** 文件與設定原始碼已建立，未在本次工作啟動容器；上述輸出為預期結果而非實測。

參考：[PostgreSQL 16 streaming replication](https://www.postgresql.org/docs/16/warm-standby.html) · [pg_basebackup](https://www.postgresql.org/docs/16/app-pgbasebackup.html) · [進階 HA 說明](../24-data-ha/postgresql-ha.md)。
