# Proxmox、VMware 與儲存備援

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
