# Grafana Loki：LogQL、Label 與物件儲存

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Label | Label | 標籤；用於識別、篩選或分組，語意依系統。 | service/env 適合作監控標籤。 |
| LogQL | Loki Query Language | Grafana Loki 日誌查詢語言。 | 依 label 選 stream 再過濾內容。 |
| Trace ID | Trace identifier | 追蹤識別碼；關聯同一請求的 spans 或日誌。 | 不適合直接當高基數 Loki label。 |
| Cardinality | Cardinality | 基數；不同 label 組合或值的數量。 | 使用 user ID 當 label 可能造成資源爆量。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |
| Ingestion | Ingestion | 資料攝取；收集及寫入後端的流程。 | 監控寫入速率與失敗。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 以標籤定位日誌與 Grafana 查詢。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Loki 主要索引 label 而非每行全文；label 應低 cardinality，request ID 保留在 structured metadata 或 log body。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Alloy / Fluent Bit"]
  N1["Loki"]
  N2["Object Storage"]
  N3["Grafana"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方 Loki Docker/Compose quickstart 下載固定版本範例；審閱 Loki、Alloy/Grafana 配置及 localhost 綁定。Loki 無內建驗證層，不能裸露。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose ps
# Grafana Explore LogQL: {job="demo"} |= "error"
```

## 4. 怎麼知道成功？

依實際 label 調整查詢，發送測試紀錄驗證完整性。

## 5. Kubernetes／容器部署方法

使用 Grafana Loki 官方 Helm 文件，依版本選擇支援的部署模式、object storage、gateway/auth、tenant、retention。

## 6. 維護、調校與排障

監控 ingestion rejection、query latency、chunk、compactor、object storage；不要將 user ID、trace ID 當高基數 label。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://grafana.com/docs/loki/latest/setup/install/docker/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
