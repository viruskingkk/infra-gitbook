# RabbitMQ：Exchange、Queue、Binding 與 ACK

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Queue | Queue | 佇列；待處理訊息的集合，具體語意依產品。 | 工作派送。 |
| Exchange | Exchange | RabbitMQ 路由元件；依類型及 binding 將訊息送至 queue。 | direct、topic、fanout。 |
| ACK | Acknowledgement | 確認訊息；表示某階段已收到或處理，依協定。 | Broker ACK 不代表交易成功。 |
| Binding | Binding | RabbitMQ exchange 與 queue 等目的地的路由關聯。 | 以 routing key 配對。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| AMQP | Advanced Message Queuing Protocol | 訊息佇列通訊協定家族，版本間不一定相容。 | RabbitMQ 常用 AMQP 0-9-1。 |
| Publisher Confirm | Publisher confirm | RabbitMQ 對發送者的 broker 確認機制。 | 與 consumer ACK 分開。 |
| Prefetch | Prefetch | 預取；限制或控制消費者提前取得的訊息量。 | RabbitMQ 以 unacked 量為重要考量。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** AMQP 訊息路由與工作佇列。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Exchange 依 routing rule 把訊息送至 queue；consumer ack 表示處理結果。Publisher confirm 與 consumer ack 是不同機制。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Producer"]
  N1["Exchange"]
  N2["Binding"]
  N3["Queue"]
  N4["Consumer"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用下方 RabbitMQ Compose Lab，管理介面 localhost:15672，AMQP localhost:5672。

**完整可複製練習配置：** [開啟 Lab](../19-labs/rabbitmq.md)。

### 操作指令／查詢範例

```bash
docker compose exec broker rabbitmq-diagnostics -q ping
docker compose exec broker rabbitmqctl list_queues name messages_ready messages_unacknowledged
```

## 4. 怎麼知道成功？

管理介面建立測試 queue、publish 並 get message；正式應用使用最小權限 vhost。

## 5. Kubernetes／容器部署方法

使用 RabbitMQ Cluster Operator，依版本設定 quorum queues、PVC、TLS、資源與跨故障域。

## 6. 維護、調校與排障

監控 ready/unacked、consumer、memory/disk alarm、connection/channel；prefetch、TTL、DLX 按 workload 調整。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.rabbitmq.com/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
