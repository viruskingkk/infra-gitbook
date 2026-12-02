# NATS 與 JetStream：輕量 Pub/Sub 及持久訊息

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| JetStream | NATS JetStream | NATS 的持久訊息、重播及消費確認能力。 | 不同於 Core NATS 的基本 pub/sub。 |
| Pub/Sub | Publish/Subscribe | 發布／訂閱；發送者發布至主題，訂閱者接收。 | NATS subject。 |
| Consumer | Consumer | 消費者；接收並處理訊息的應用。 | 通知 worker。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 低延遲訊息、request-reply、stream。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Core NATS 為輕量 pub/sub；JetStream 提供持久化、ack 及重播。兩者交付語意不同。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Publisher"]
  N1["NATS subject"]
  N2["Subscriber / JetStream"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方 NATS Docker 文件啟用隔離 Lab；若使用 JetStream 須設定持久 storage 與容量。

### 操作指令／查詢範例

```bash
docker run -d --name nats-lab -p 127.0.0.1:4222:4222 nats:2.11-alpine
docker logs --tail 30 nats-lab
```

## 4. 怎麼知道成功？

使用官方 nats CLI 執行 sub demo 與 pub demo hello，確認訊息傳遞。

## 5. Kubernetes／容器部署方法

使用官方 NATS Helm chart，依需求配置 JetStream PVC、cluster routes、auth/TLS 及 monitoring。

## 6. 維護、調校與排障

監控 slow consumer、subscriptions、connection、pending、JetStream storage/replicas；按 subject 與 account 設定權限。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.nats.io/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
