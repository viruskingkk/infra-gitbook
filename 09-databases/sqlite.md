# SQLite：嵌入式資料庫與 WAL

> **學習目標：** 單機應用、工具與小型資料持久化。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

SQLite 無需獨立 server，應用直接讀寫檔案。適合嵌入式或低競爭寫入，不適合作為多台獨立 writer 的共享網路資料庫。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Application"]
  N1["SQLite library"]
  N2["DB file / WAL"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用系統套件管理器安裝 sqlite3（例如 Debian/Ubuntu 的 apt install sqlite3）。在空白 Lab 目錄建立 lab.db。

### 操作指令／查詢範例

```bash
sqlite3 lab.db 'CREATE TABLE IF NOT EXISTS demo(id INTEGER PRIMARY KEY, name TEXT);'
sqlite3 lab.db 'INSERT INTO demo(name) VALUES ("hello"); SELECT * FROM demo;'
sqlite3 lab.db '.backup lab-backup.db'
sqlite3 lab-backup.db 'PRAGMA integrity_check;'
```

## 4. 怎麼知道成功？

integrity_check 回傳 ok；驗證備份內容。不要在活躍寫入時只複製主 DB 檔忽略 WAL。

## 5. Kubernetes／容器部署方法

由應用 Pod 掛載支援鎖定的持久卷，依需求限制 writer；SQLite 無需獨立 StatefulSet/Service。

## 6. 維護、調校與排障

視應用啟用 WAL、busy_timeout 與索引；監控 lock、DB 檔成長與 checkpoint。避免在不支援鎖定語意的 NFS 上直接使用 WAL。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://sqlite.org/docs.html)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
