# Redis Insight：GUI 查詢與安全操作

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Redis Insight | Redis Insight | Redis 的圖形管理與分析客戶端，不是資料庫伺服器。 | 瀏覽 key、TTL 及記憶體。 |
| TTL | Time to Live | Key 的剩餘存活時間。 | -1 無期限；-2 不存在。 |
| SCAN | SCAN | Redis 漸進式遍歷 key 的命令。 | 以 cursor 逐批查詢，可能重複回傳。 |
| GUI | Graphical User Interface | 圖形使用者介面。 | Redis Insight 或 AWX。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Redis 管理、Key 檢視、TTL 與分析。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Redis Insight 是管理客戶端，不是 Redis server。用於瀏覽 keys、記憶體與 TTL，操作權限由後端 Redis ACL 決定。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Operator"]
  N1["Redis Insight"]
  N2["Authorized Redis instance"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方 Docker 文件選擇 redis/redisinsight 支援 tag，將 5540 綁 localhost，配置 /data（依版本）；連接 Redis Lab 的網路名稱與認證。

### 操作指令／查詢範例

```bash
docker run -d --name redisinsight-lab -p 127.0.0.1:5540:5540 -v redisinsight_lab:/data redis/redisinsight:2.70
# 瀏覽 http://127.0.0.1:5540
```

## 4. 怎麼知道成功？

在隔離 Lab 連接 Redis，查看 demo key、TTL；核對所選 tag 是否可用，若版本不同依官方文件調整。

## 5. Kubernetes／容器部署方法

通常以受控內部 GUI 或本機工具使用；若放 K8s，使用持久化與受控存取，禁止直接公開管理 UI。

## 6. 維護、調校與排障

正式以唯讀 ACL 及 SCAN，避免 KEYS *、FLUSHALL、無限制 bulk edit；維護連線憑證與 UI 更新。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://redis.io/docs/latest/operate/redisinsight/install/install-on-docker/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
