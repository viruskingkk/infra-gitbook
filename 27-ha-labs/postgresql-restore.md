# PostgreSQL：pg_dump、pg_restore 與資料一致性驗證

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |
| PITR | Point-in-Time Recovery | 時間點還原；利用備份及變更日誌回復至指定時間。 | 需要完整且相容的備份與日誌。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| WAL | Write-Ahead Log | 預寫式日誌；先記錄變更再更新資料頁等結構。 | PostgreSQL 恢復及 streaming replication；SQLite 也有自己的 WAL。 |
| Schema | Database schema | 資料庫結構；表、欄位、索引等定義。 | 版本發布需驗證 schema 相容性。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


此 Lab 延伸既有 [PostgreSQL 單節點 Compose](../19-labs/postgresql.md)，用合成資料做邏輯備份與獨立 DB 還原。備份不是 streaming replication，也不是 PITR。只對無真實資料的 Lab 操作。

```mermaid
flowchart LR
  A["Lab source DB"] --> D["pg_dump custom archive"]
  D --> H["SHA-256"]
  D --> R["pg_restore into separate DB"]
  R --> V["Count / data comparison"]
```

## 1. 建立測試資料與備份

在既有 PostgreSQL Compose Lab 目錄中先確認 db 已就緒。使用唯一表名，若已存在請停止並選新的 Lab，避免覆寫。

```bash
docker compose exec -T db psql -U lab -d lab -v ON_ERROR_STOP=1 <<'SQL'
CREATE TABLE restore_demo (
  id integer PRIMARY KEY,
  message text NOT NULL
);
INSERT INTO restore_demo VALUES (1,'alpha'),(2,'beta'),(3,'gamma');
SQL
umask 077
docker compose exec -T db pg_dump -U lab -d lab -Fc > handbook-restore.dump
sha256sum handbook-restore.dump > handbook-restore.dump.sha256
sha256sum -c handbook-restore.dump.sha256
```

## 2. 還原至另一個 DB

以下 createdb 需在同一已核准 Lab，且 restore_lab 不存在。若建立失敗，停止，不對已存在的 DB 執行 restore。

```bash
docker compose exec -T db createdb -U lab restore_lab &&
docker compose exec -T db pg_restore -U lab -d restore_lab --exit-on-error < handbook-restore.dump
docker compose exec -T db psql -U lab -d restore_lab -v ON_ERROR_STOP=1 -c 'SELECT * FROM restore_demo ORDER BY id;'
```

預期 id=1、2、3 及對應文字。另與來源進行實際結果比對。

```bash
set -e
docker compose exec -T db psql -U lab -d lab -At -c 'SELECT id,message FROM restore_demo ORDER BY id;' > source.txt
docker compose exec -T db psql -U lab -d restore_lab -At -c 'SELECT id,message FROM restore_demo ORDER BY id;' > restored.txt
diff -u source.txt restored.txt
```

無差異才通過本測試表驗收。這不是完整應用驗收，亦未涵蓋所有 schema、roles、extensions、外部依賴與 WAL。

## 3. Production 注意事項

備份要加密、限制存取、獨立保存並設定保留；pg_dump 的版本與目標相容性需驗證，roles/global objects 與 PITR 另行規劃。此 Lab 的兩個 DB 位於同一容器，只示範邏輯還原，不能證明跨故障域 DR。

**驗證狀態：** 操作教學，未在本次工作啟動 DB 實測。參考：[官方備份文件](https://www.postgresql.org/docs/16/backup.html) · [DR 演練](../26-practice/disaster-recovery-drill.md)。
