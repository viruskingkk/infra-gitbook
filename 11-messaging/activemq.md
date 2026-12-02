# Apache ActiveMQ：Classic 與 Artemis

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Broker | Message broker | 訊息代理；接收、儲存或路由訊息。 | Kafka、RabbitMQ broker。 |
| Queue | Queue | 佇列；待處理訊息的集合，具體語意依產品。 | 工作派送。 |
| JMS | Java Message Service | Java 訊息 API 規格，現稱 Jakarta Messaging 的相關演進。 | ActiveMQ 的常見客戶端介面。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |
| Topic | Topic | 主題；依名稱組織訊息或事件。 | orders topic。 |
| DLQ | Dead Letter Queue | 死信佇列；保存符合失敗或路由條件的訊息。 | 供受控調查及重放。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** JMS、Queue、Topic 與 Broker 持久化。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

ActiveMQ Classic 與 Artemis 是不同 broker 實作；配置、image、HA 與管理指令不同，不應混用。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["JMS Producer"]
  N1["Broker"]
  N2["Queue / Topic"]
  N3["JMS Consumer"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

從官方 Classic Docker Image 文件選已支援版本；設定認證、loopback ports 與隔離 Lab。Artemis 需另依其官方容器文件。

### 操作指令／查詢範例

```bash
docker ps
docker logs --tail 50 activemq
# Classic 管理 Web UI 通常為 localhost:8161；核對所選版本配置
```

## 4. 怎麼知道成功？

建立測試 queue，使用官方 CLI/JMS sample 送收訊息；確認持久化、ack 及 restart 後資料。

## 5. Kubernetes／容器部署方法

使用對應產品支援的 Operator/部署方式，設定 PVC、broker.xml 或 Classic 配置、TLS、master/replica 或適用 HA。

## 6. 維護、調校與排障

觀察 queue depth、inflight、store/temp usage、consumer 連線；設定 DLQ、redelivery、流量與磁碟限制。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://activemq.apache.org/components/classic/documentation/docker-image)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
