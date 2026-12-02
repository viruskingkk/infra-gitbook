# Apache RocketMQ：NameServer、Broker、Proxy 與 Consumer

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| NameServer | RocketMQ NameServer | RocketMQ 的路由資訊服務。 | 提供 broker/topic 路由。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| Producer | Producer | 生產者；發送訊息的應用。 | 訂單系統發布事件。 |
| Topic | Topic | 主題；依名稱組織訊息或事件。 | orders topic。 |
| Lag | Consumer / replication lag | 落後量；已產生資料與處理或複寫進度的差距。 | 可用訊息數、位元組或時間衡量，依產品。 |
| DLQ | Dead Letter Queue | 死信佇列；保存符合失敗或路由條件的訊息。 | 供受控調查及重放。 |
| Retry | Retry | 重試；失敗後再次執行。 | 需要上限、退避及冪等。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 分散式訊息傳遞、順序與重試。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

NameServer 提供路由；Broker 儲存訊息；5.x Proxy 提供部分 client 協定入口。版本差異影響 client、port 與部署方式。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Producer"]
  N1["Proxy / Broker"]
  N2["Topic / Queue"]
  N3["Consumer"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用官方 RocketMQ Docker Compose quickstart 的同一版本模板，先取得並審閱 compose、broker.conf；只允許 Lab network。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose ps
docker compose logs --tail 50
```

## 4. 怎麼知道成功？

依所選版 quickstart 的 producer/consumer sample 完成收發；核對 topic、路由與 proxy 日誌。

## 5. Kubernetes／容器部署方法

依 Apache RocketMQ 官方 Kubernetes 部署或適配版本的 Operator，分離 NameServer、Broker/PVC 與 Proxy；單副本 Lab 不代表可靠 HA。

## 6. 維護、調校與排障

監控 consumer lag、commitlog disk、broker/NameServer route、retry/DLQ、flush latency；確認訊息保留、複製與 failover 策略。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://rocketmq.apache.org/docs/quickStart/03quickstartWithDockercompose/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
