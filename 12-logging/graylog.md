# Graylog：Input、Stream、Pipeline 與 Index Set

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Index Set | Index Set | Graylog 管理一組索引及其生命週期的配置。 | 依資料與保留需求分組。 |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 集中日誌管理、解析及告警。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Graylog 將日誌接入 input、分類 stream、pipeline 解析與後端索引。新舊版本依賴 MongoDB、Data Node 或 OpenSearch，需遵守版本矩陣。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Syslog / GELF"]
  N1["Input"]
  N2["Pipeline / Stream"]
  N3["Search"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

選擇官方 Graylog Docker Compose 版本，先配置 password secret、管理密碼 hash、依賴及 localhost；不得混用不同版本後端。

### 操作指令／查詢範例

```bash
docker compose config -q
docker compose up -d
docker compose logs --tail 50
```

## 4. 怎麼知道成功？

建立 Lab input，發送一筆 synthetic log，搜尋並確認 stream、索引與 timestamp。

## 5. Kubernetes／容器部署方法

使用官方支援部署方式；若自建 Kubernetes，規劃 Graylog、MongoDB、搜尋後端與 PVC/secret/TLS，而非只啟動 Web container。

## 6. 維護、調校與排障

監控 journal utilization、processing rate、index health、retention、pipeline failure；避免大量無限索引。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://go2docs.graylog.org/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
