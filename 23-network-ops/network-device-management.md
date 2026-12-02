# Switch、Router、Firewall 與設備配置管理

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| VLAN | Virtual Local Area Network | 虛擬區域網路；二層邏輯分隔。 | 同一交換器劃分管理與應用網。 |
| BGP | Border Gateway Protocol | 邊界閘道協定；交換網路可達前綴與路由屬性。 | 企業路由器向雲端廣告 10.90.20.0/24。 |
| CE | Customer Edge | 企業端邊界路由設備。 | IDC 的專線交接路由器。 |
| PE | Provider Edge | 電信商／服務商邊界設備。 | 與企業 CE 或接入網互連。 |
| CRC | Cyclic Redundancy Check | 循環冗餘檢查；鏈路錯誤計數可反映封包損壞。 | 光纖/SFP 異常可能伴隨 CRC error。 |
| MTU | Maximum Transmission Unit | 最大傳輸單元；鏈路可承載的最大封包大小（依層級）。 | VPN 封裝可能使有效 IP MTU 降低。 |
| L2 | Layer 2 / Data Link Layer | 資料鏈結層；在本地鏈路以 MAC 等資訊傳輸。 | Ethernet、VLAN、交換器。 |
| L3 | Layer 3 / Network Layer | 網路層；以 IP 與路由跨網段傳輸。 | Router、IP route。 |
| DNS | Domain Name System | 網域名稱系統；將名稱解析為 IP 等紀錄。 | app.example.com 對應服務入口。 |
| NAT | Network Address Translation | 網路位址轉換；改寫封包 IP 等資訊。 | 私有 VM 經 NAT 連外。 |
| ACL | Access Control List | 存取控制清單；定義哪些來源或身份可執行特定操作。 | 防火牆規則或 Redis ACL。 |
| ASN | Autonomous System Number | 自治系統編號；BGP 用來辨識路由管理域。 | Lab 用 65010，正式依配發及政策。 |
| Prefix | Network prefix | 網路前綴；表示一段可路由的 IP 範圍。 | 10.10.0.0/16。 |
| RIB | Routing Information Base | 路由資訊庫；儲存路由資訊及選路結果，依設備實作。 | BGP 學到的 route 不一定進入轉送表。 |
| FIB | Forwarding Information Base | 轉送資訊庫；設備實際用來轉送封包的表。 | BGP up 但不通時需核對 FIB。 |
| SFP | Small Form-factor Pluggable | 小型可插拔收發模組。 | 光纖或銅線介面需核對相容性。 |
| RTT | Round-Trip Time | 往返時間；封包往返目的端的延遲。 | 評估跨雲 DB 同步。 |
| FRR | FRRouting | 開源路由軟體套件。 | 隔離 Lab 模擬 BGP。 |
| Prefix filter | Prefix filter | 路由前綴過濾。 | 只收送核准網段。 |
| Route leak | Route leak | 路由意外傳播至不應接收的網路。 | 可能造成流量誤送。 |
| BGP peer | Border Gateway Protocol peer | BGP 鄰居，交換路由的對端。 | CE 與雲端 edge。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| Rollback | Rollback | 回滾；將版本或配置回到已知可用狀態。 | 應用回滾不等於資料庫回復。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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
