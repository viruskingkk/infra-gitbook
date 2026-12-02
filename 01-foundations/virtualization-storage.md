# Proxmox、VMware 與儲存備援

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| RAID | Redundant Array of Independent Disks | 磁碟陣列；組合磁碟以取得效能或容錯，依等級而異。 | RAID 1 鏡像；RAID 0 無容錯，均非備份。 |
| SAN | Storage Area Network | 儲存區域網路；通常提供區塊儲存。 | iSCSI 或 Fibre Channel LUN。 |
| NAS | Network Attached Storage | 網路附加儲存；透過網路提供檔案共享。 | NFS、SMB。 |
| Container | Container | 隔離的執行程序環境，通常共用 host kernel。 | 不等同完整 VM。 |
| RTO | Recovery Time Objective | 復原時間目標；服務允許中斷多久。 | 例如希望 15 分鐘內恢復，並非實測結果。 |
| RPO | Recovery Point Objective | 復原點目標；可接受回復點與故障時間的差距。 | 5 分鐘 RPO 代表可接受至多約 5 分鐘的資料遺失窗口。 |
| Fencing | Fencing | 隔離故障或舊主節點，防止其繼續寫入。 | DB 選主時避免雙主寫入。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


## 從硬體到虛擬化

我曾處理實體伺服器上架、RAID、BIOS／Firmware、硬體更換，以及 VMware ESXi／vCenter、Proxmox Cluster／HA、SAN／NAS 和 VM 備份還原。這些經驗讓我在容器平台異常時仍能追查到底層故障域。

## 架構選擇

| 技術 | 適用場景 | 主要風險 |
|---|---|---|
| VM | 多 OS、隔離、既有應用 | 資源超配、儲存瓶頸 |
| Container | 一致交付、快速擴縮 | 共用核心、權限與供應鏈 |
| RAID | 磁碟容錯或效能 | 同時故障、重建風險、非備份 |
| SAN / NAS | 共享儲存、集中管理 | 網路、控制器、容量及延遲 |

Proxmox HA 的基本前提包含健康 quorum、可靠 fencing 及可供目標節點使用的 VM 資料。不能單靠設定 HA 選項就保證任意節點故障後可用。

```bash
# 在授權的 Proxmox 管理節點執行唯讀查詢
pvecm status
pvesm status
ha-manager status
qm list
```

## 維運檢核

- VM 與 Kubernetes 節點 placement 依實體故障域分散。
- 預留節點故障後仍可承載關鍵負載的容量。
- 備份需與來源故障域分離；定期還原到隔離環境。
- 韌體升級需確認相容性、維護窗口、回復程序及監控。

驗收：測試故障切換、獨立備份還原、網路及儲存連線，記錄實際 RTO/RPO。
