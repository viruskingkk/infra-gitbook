# TCP/IP、VLAN、Routing、DNS、NAT 與 Firewall

> **學習目標：** 封包從應用程式經作業系統與網路設備到達目標；故障排查需逐層縮小範圍。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

VLAN 是二層邏輯分隔；路由負責三層轉送；NAT 改寫位址；防火牆依規則允許或阻止。VLAN 本身不保證安全隔離。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["DNS"]
  N2["VLAN / Switch"]
  N3["Router / Firewall"]
  N4["LB"]
  N5["Service"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
  N4 --> N5
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

於隔離 Lab 建立兩個子網與受控路由，畫出 gateway、ACL 與服務 port。不要在未知網路上任意掃描。

### 操作範例

```bash
ip -br addr
ip route
getent ahosts example.com
ss -lnt
curl -I --connect-timeout 5 https://example.com
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

依路由、DNS、TCP handshake、TLS、HTTP 狀態逐層定位。ping 失敗可能是 ICMP 被阻擋，不代表服務不可用。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

對核准的測試目標確認 route、port 與應用回應；記錄正常及異常對照。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.rfc-editor.org/rfc/rfc1122)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
