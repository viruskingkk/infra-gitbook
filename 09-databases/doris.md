# Apache Doris：FE、BE、OLAP 與日誌

> **學習目標：** MPP 分析資料庫、資料匯入與 SQL 聚合。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

FE 負責元資料、查詢規劃與調度；BE 執行查詢並儲存資料（傳統整合部署）。不同版本也有存算分離架構。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Client / Stream Load"]
  N1["FE planner"]
  N2["BE execution / Storage"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用官方 4.x Quick Start 的 Docker 版本與對應硬體要求；在獨立 Lab 啟動 FE/BE。不要混用不同 release 的 image、配置或安裝腳本。

### 操作指令／查詢範例

```bash
mysql -h 127.0.0.1 -P 9030 -u root
# 連線後執行：
# SHOW FRONTENDS;
# SHOW BACKENDS;
```

## 4. 怎麼知道成功？

確認 FE/BE Alive、建立測試表與批次匯入，再查詢聚合結果。初始 root 可能無密碼，只限隔離 Lab，正式需立即配置認證。

## 5. Kubernetes／容器部署方法

依官方 Doris Operator 安裝對應版本，配置 FE/BE 資源、PVC、故障域及 metadata backup。不能把單節點 Docker quickstart 當成 HA。

## 6. 維護、調校與排障

觀察 compaction、tablet 數量、load failure、query profile、memory、磁碟。依資料分佈選 distribution key、partition、replication。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://doris.apache.org/docs/4.x/getting-started/quick-start/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
