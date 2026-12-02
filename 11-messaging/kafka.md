# Apache Kafka：Topic、Partition、Consumer Group 與 KRaft

> **學習目標：** 分散式事件串流與重播。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Partition 內提供順序；consumer group 分配 partition。KRaft 管理 metadata，現代 Kafka 不一定需要 ZooKeeper，依版本確認。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Producer"]
  N1["Topic / Partition"]
  N2["Broker"]
  N3["Consumer group"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方 Kafka Quickstart 使用相符的 apache/kafka image；下方命令示範官方 4.x single-node Lab（非 HA）。

### 操作指令／查詢範例

```bash
docker run -d --name kafka-lab -p 127.0.0.1:9092:9092 apache/kafka:4.0.0
docker exec kafka-lab /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic demo --partitions 1 --replication-factor 1
docker exec kafka-lab /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --describe --topic demo
```

## 4. 怎麼知道成功？

依 quickstart 使用 console producer/consumer，確認寫入、讀取與 consumer offset。

## 5. Kubernetes／容器部署方法

使用 Strimzi 等維護中的 Kafka Operator，設定 KRaft controller/broker、listener、replication factor、min.insync.replicas 與 persistent storage。

## 6. 維護、調校與排障

監控 consumer lag、under-replicated partitions、ISR、disk、request latency；依吞吐及 key 分布決定 partition，控制 retention。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kafka.apache.org/40/getting-started/quickstart/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
