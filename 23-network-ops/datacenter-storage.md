# 機房、RAID、SAN/NAS、VM 與容量維護

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| RAID | Redundant Array of Independent Disks | 磁碟陣列；組合磁碟以取得效能或容錯，依等級而異。 | RAID 1 鏡像；RAID 0 無容錯，均非備份。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| SAN | Storage Area Network | 儲存區域網路；通常提供區塊儲存。 | iSCSI 或 Fibre Channel LUN。 |
| NAS | Network Attached Storage | 網路附加儲存；透過網路提供檔案共享。 | NFS、SMB。 |
| IOPS | Input/Output Operations per Second | 每秒 I/O 操作數；衡量儲存工作量。 | 需搭配區塊大小及延遲。 |
| IDC | Internet Data Center | 資料中心／機房；集中放置伺服器及網路設備的場所。 | 台灣地端機房。 |
| Snapshot | Snapshot | 快照；保存某時間點的資料或資源狀態。 | 與來源同故障域的快照不一定是獨立備份。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 實體基礎設施需要硬體相容性、故障域、維護窗口及獨立備援。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

RAID 0 無容錯；RAID 1 鏡像；RAID 5/6 parity；RAID 10 條帶鏡像。RAID 10 容錯取決於故障磁碟分布。RAID 不等於備份。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Rack / Power"]
  N1["Compute"]
  N2["SAN / NAS / RAID"]
  N3["VM"]
  N4["Service"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先盤點實體序號（內部保存）、電源、NIC、HBA、RAID controller、磁碟、韌體、保固及 VM 對應。Linux Lab 可唯讀檢查裝置及 filesystem。

### 操作範例

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt
df -hT
# Proxmox 管理端：pvesm status; pvecm status
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

調校以實測 IOPS/latency、queue depth、storage path 和 workload 為基礎。RAID rebuild、firmware 更新及 multipath 變更須先評估風險。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

驗證冗餘電源/網路/儲存路徑、備份還原及故障後容量；禁止未核准拔盤或斷電。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://pve.proxmox.com/pve-docs/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
