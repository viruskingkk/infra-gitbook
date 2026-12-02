# TiDB：分散式 SQL、TiKV、PD 與 TiCDC

> **學習目標：** 水平擴展 SQL 與 CDC。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

TiDB 為 MySQL 相容的分散式 SQL，TiKV 儲存資料，PD 管理叢集元資料及調度；TiCDC 為變更資料擷取。相容不代表所有 MySQL 行為相同。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["MySQL client"]
  N1["TiDB SQL"]
  N2["TiKV / Raft"]
  N3["PD scheduling"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依 PingCAP 官方 Quick Start 安裝 TiUP，於 Lab 執行 tiup playground；單機 playground 不適合正式環境或完整壓測。

### 操作指令／查詢範例

```bash
tiup playground
# 另一終端依 playground 輸出的位址連線
mysql --host 127.0.0.1 --port 4000 -u root
```

## 4. 怎麼知道成功？

SELECT VERSION();；使用 TiUP 輸出與 dashboard 檢查元件健康。

## 5. Kubernetes／容器部署方法

以 TiDB Operator 官方安裝方式建立 TidbCluster，確認版本矩陣、storage class、PD/TiKV quorum 與備份。

## 6. 維護、調校與排障

觀察 region hotspot、transaction conflict、PD/TiKV latency、磁碟及 TiCDC checkpoint lag。先辨別下游阻塞再考慮重啟。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.pingcap.com/tidb/stable/quick-start-with-tidb/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
