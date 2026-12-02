# Infra：實體、虛擬化、網路及儲存基礎

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Infra | Infrastructure | 基礎架構；提供運算、網路、儲存等服務底座。 | 例如管理 VM、機房與雲端資源。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| RAID | Redundant Array of Independent Disks | 磁碟陣列；組合磁碟以取得效能或容錯，依等級而異。 | RAID 1 鏡像；RAID 0 無容錯，均非備份。 |
| IDC | Internet Data Center | 資料中心／機房；集中放置伺服器及網路設備的場所。 | 台灣地端機房。 |
| SAN | Storage Area Network | 儲存區域網路；通常提供區塊儲存。 | iSCSI 或 Fibre Channel LUN。 |
| NAS | Network Attached Storage | 網路附加儲存；透過網路提供檔案共享。 | NFS、SMB。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| NTP | Network Time Protocol | 網路時間協定。 | 維持主機時間一致，避免認證與日誌問題。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 從機房到混合雲。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

基礎架構包含電力、實體伺服器、網路、儲存、VM、作業系統及身分管理。HA 要跨故障域，RAID 不等於備份。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Compute"]
  N1["Network"]
  N2["Storage"]
  N3["Virtualization"]
  N4["Services"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

在獨立 Lab VM 建立網路、磁碟與系統清冊。依公司標準盤點 VLAN、IP、MTU、NTP、DNS、韌體、RAID 與故障域。

### 操作指令／查詢範例

```bash
lsblk -f
ip -br addr
ip route
findmnt
uptime
```

## 4. 怎麼知道成功？

檢查容量、連通及備份還原；實體主機須確認雙電源、網路路徑及設備支援情況。

## 5. Kubernetes／容器部署方法

Kubernetes node placement 需分散實體宿主，CSI storage 須驗證故障切換；不把多個 VM 等同多個故障域。

## 6. 維護、調校與排障

定期盤點生命週期、EOL、容量預警、韌體相容性及異地復原。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://pve.proxmox.com/pve-docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
