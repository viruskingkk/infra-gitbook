# 防火牆與網路安全規則：從需求到驗證

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 正確的規則要辨識流向、來源、目的、protocol、port 與既有規則順序。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Linux INPUT/FORWARD/OUTPUT 用途不同；nftables 與 iptables 後端依 OS 而定。NetworkPolicy 不是所有 CNI 都支援相同能力。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Request"]
  N1["Rule review"]
  N2["Change window"]
  N3["Connectivity test"]
  N4["Audit"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在隔離 VM 先備份規則、建立連通矩陣及 console 回復方式。以下只讀取規則；不直接修改正式防火牆。

### 操作範例

```bash
sudo nft list ruleset
sudo iptables -S
ip route
ss -lnt
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

只用實際部署的防火牆管理方式，不同 backend 不混用。變更應先確認管理連線、狀態追蹤及對稱路由；避免 flush 全部規則。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

使用核准測試端驗證允許/拒絕及管理通道；記錄規則差異、責任人與回復方式。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://wiki.nftables.org/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
