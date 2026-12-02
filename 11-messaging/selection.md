# MQ 選型：Queue、Topic、Event Streaming

> **學習目標：** 非同步、解耦、重試與背壓。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

RabbitMQ/ActiveMQ 常用工作佇列及路由；Kafka/Pulsar/RocketMQ 偏事件串流或分散式訊息。各自支援多種 delivery semantics。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Producer"]
  N1["Broker / Topic"]
  N2["Consumer"]
  N3["ACK / Retry"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

用假資料設計 producer、consumer、訊息 ID、重試與 dead-letter queue；先定義延遲、吞吐、順序、保留與交付語意。

### 操作指令／查詢範例

```bash
docker compose ps
docker compose logs --tail 50
```

## 4. 怎麼知道成功？

發送一筆測試事件，驗證消費、ack、重複與失敗重試。不要把 broker ack 等同業務成功。

## 5. Kubernetes／容器部署方法

使用產品支援 Operator/chart，設定 storage、broker identity、listener、authentication、replication 與監控。

## 6. 維護、調校與排障

至少一次交付可能重複，consumer 應具冪等性；監控 lag/backlog、disk、DLQ、publish failure。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.rabbitmq.com/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
