# Switch、Router、Firewall 與設備配置管理

> **學習目標：** 網路治理以資產、拓撲、變更與備份為核心。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

設備廠牌及 OS 不同，CLI 與 module 不可互相套用。SNMPv3 優先使用 authPriv，管理網路及帳號獨立。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["CMDB / NetBox"]
  N1["Authorized automation"]
  N2["Switch / Router / Firewall"]
  N3["Config backup"]
  N4["Audit"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

建立虛構 inventory，記錄設備型號、OS、管理 IP、介面、VLAN、路由、連線及 owner。透過廠商支援的 SSH/API 或 Ansible network collection 取得唯讀狀態。

### 操作範例

```bash
ansible-galaxy collection list
# Cisco IOS XE 類設備的唯讀範例（僅獲准設備）：
# show version
# show interfaces status
# show ip route
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

備份 running/startup config 時加密保存，diff 先審查。網路設定含金鑰及拓撲，禁止公開。確認 console/OOB 回復路徑再變更。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認配置版本、變更前後介面及路由、ACL 連通矩陣與 rollback 演練。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.ansible.com/ansible/latest/network/index.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

## 混合雲專線交付與日常設備治理

地端 CE/PE、核心交換器及防火牆需納入統一 CMDB。每條線記錄電信商、電路編號、速率、實體路徑、CE/PE port、VLAN、BGP peer、ASN、告警、聯絡窗口及維護責任。雙線要確認實體故障域，不只看不同 VLAN。

| 設備面 | 唯讀證據 | 常見問題 |
|---|---|---|
| 光纖/實體介面 | 光功率、CRC、errors、flaps | 接頭、SFP、速率 |
| VLAN/L2 | tag、MAC learning、port config | VLAN mismatch |
| L3/BGP | peer state、RIB/FIB、prefix filter | route leak、return route |
| Firewall | allow/deny、session、NAT、HA | 非對稱路由 |
| NMS | RTT、loss、利用率、告警 | 監控只看 interface UP |

FRR Lab：vtysh -c 'show bgp ipv4 unicast summary'、vtysh -c 'show ip route bgp'。實際 Cisco、Juniper、Fortinet 等產品指令不同；使用已核准廠商文件，不混用設定。專線變更前先存加密 config、確認 OOB 管理、維護窗口、回復責任及 failover 容量。

完整六雲設定、拉線、BGP 過濾、私網 DNS 及雙向驗收見：[混合雲內網與專線實戰](../20-cloud/hybrid-network.md)。
