# Zabbix：Agent、Server、Proxy、Trigger

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Retention | Retention | 保留政策；資料保存多久或多少。 | 日誌 30 天是示意，不是通用標準。 |
| SNMP | Simple Network Management Protocol | 簡易網路管理協定；查詢設備狀態等。 | 交換器介面與流量監控，優先受控 SNMPv3。 |
| IPMI | Intelligent Platform Management Interface | 智慧平台管理介面；常用於硬體帶外監控與管理。 | 管理網路需隔離。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 主機、網路及設備監控。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Zabbix 透過 agent、SNMP、IPMI 或其他 checks 收集資料；Trigger 判斷異常，Action 負責通知。Proxy 適合分區或遠端收集。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Agent / SNMP"]
  N1["Zabbix Server / Proxy"]
  N2["DB"]
  N3["Frontend"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方 Docker 安裝選擇同版本 server、web、DB image；先準備支援的 MySQL/PostgreSQL，配置認證與 isolated network。

### 操作指令／查詢範例

```bash
docker compose ps
docker compose logs --tail 50
# Zabbix UI: Configuration/Data collection → Hosts → Latest data
```

## 4. 怎麼知道成功？

以 Lab host 驗證 agent connectivity、template、item、trigger 及通知。

## 5. Kubernetes／容器部署方法

若部署於 Kubernetes，參考產品支援的 chart/部署指南；外部 DB、PVC、proxy 及 agent DaemonSet 分別管理。

## 6. 維護、調校與排障

監控 history/trend DB 成長、poller busy、queue、proxy backlog；設置 retention、template inheritance 與告警去重。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.zabbix.com/documentation/current/en/manual/installation/containers)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
