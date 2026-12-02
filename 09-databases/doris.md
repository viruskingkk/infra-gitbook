# Apache Doris：FE、BE、OLAP 與日誌

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| FE | Frontend | Apache Doris 中負責元資料、查詢規劃及協調的元件。 | 此處不是一般網站前端。 |
| BE | Backend | Apache Doris 傳統部署中負責執行及儲存資料的元件。 | 存算分離架構需依版本區分。 |
| OLAP | Online Analytical Processing | 線上分析處理；偏大量資料掃描與聚合。 | 報表及日誌分析。 |
| SQL | Structured Query Language | 結構化查詢語言；操作關聯式資料等系統。 | SELECT、INSERT、UPDATE。 |
| Replication | Replication | 複寫；將資料變更同步至其他節點。 | 非同步可能落後，複寫不等於備份。 |
| Compaction | Compaction | 整理及合併儲存資料的過程。 | Doris/LSM 類系統降低碎片等成本。 |
| MPP | Massively Parallel Processing | 大規模平行處理；多節點分工執行查詢。 | Doris 分散式分析。 |
| Tablet | Tablet | 分散式資料庫的資料分片儲存單位，定義依產品。 | Doris tablet 健康與副本。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
