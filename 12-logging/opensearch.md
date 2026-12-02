# OpenSearch 與 Dashboards

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| JVM | Java Virtual Machine | Java 虛擬機；執行 Java 程式。 | Elasticsearch/OpenSearch 需觀察 heap 與 GC。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 搜尋分析、日誌索引與安全。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

OpenSearch 為搜尋及分析平台，與 Elastic Stack 的 API、插件、版本及授權不完全相容。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Collector"]
  N1["OpenSearch"]
  N2["Dashboards"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

從官方 Docker quickstart 下載同版本 compose；設定版本要求的初始管理密碼及 TLS，在隔離 Lab 驗證。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose logs --tail 50
# Dashboards Dev Tools: GET _cluster/health
```

## 4. 怎麼知道成功？

確認登入、索引及 synthetic log 搜尋；不以關閉 security plugin 作正式部署。

## 5. Kubernetes／容器部署方法

使用 OpenSearch 官方 Kubernetes Operator 或維護中的 Helm chart；配置 security、PVC、cluster-manager quorum 與 fault domains。

## 6. 維護、調校與排障

觀察 JVM heap、shards、disk watermarks、query/indexing latency；Index State Management 控制生命週期。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.opensearch.org/latest/install-and-configure/install-opensearch/docker/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
