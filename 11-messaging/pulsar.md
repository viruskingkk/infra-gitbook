# Apache Pulsar：Broker、BookKeeper、Topic 與 Subscription

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| Subscription | Subscription | 訂閱；定義消費進度及分配語意，依 MQ 產品。 | Pulsar subscription。 |
| BookKeeper | Apache BookKeeper | 分散式持久化日誌儲存系統。 | Pulsar 使用 bookie 儲存 ledger。 |
| Topic | Topic | 主題；依名稱組織訊息或事件。 | orders topic。 |
| Backlog | Backlog | 積壓；尚待處理的工作或訊息。 | 輸入長期大於處理量時增加。 |
| Ledger | Ledger | BookKeeper 的追加式紀錄序列。 | Pulsar 持久訊息的底層儲存單位。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 存算分離訊息串流與多租戶。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Pulsar Broker 處理 client traffic，BookKeeper 提供持久化 ledger；metadata service 管理拓撲。Subscription 模式影響分配與順序。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Producer"]
  N1["Pulsar Broker"]
  N2["BookKeeper"]
  N3["Subscription"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用官方 standalone Docker Quickstart，選擇支援的版本與磁碟要求。下方示範映射 localhost。

### 操作指令／查詢範例

```bash
docker run -d --name pulsar-lab -p 127.0.0.1:6650:6650 -p 127.0.0.1:8080:8080 apachepulsar/pulsar:4.0.0 bin/pulsar standalone
docker exec pulsar-lab bin/pulsar-admin brokers healthcheck
```

## 4. 怎麼知道成功？

依官方 CLI 建立 topic，啟動 consumer subscription 再發送測試訊息；確認 backlog 與 ack。

## 5. Kubernetes／容器部署方法

使用 Apache Pulsar Helm chart（官方文件版本），規劃 Broker、BookKeeper、metadata service、PVC 與反親和。

## 6. 維護、調校與排障

監控 backlog、bookie disk、ledger latency、subscription、broker throughput；依 retention/TTL 與 storage 配置容量。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://pulsar.apache.org/docs/4.0.x/standalone-docker/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
