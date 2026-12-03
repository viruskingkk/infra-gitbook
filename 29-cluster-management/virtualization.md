# 虛擬化集群：Proxmox、VMware vSphere、HA 與 VM 遷移

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 名詞備註
| 名詞 | 全名／中文 | 用途 |
|---|---|---|
| Hypervisor | 虛擬機監控程式 | 執行 VM，如 ESXi、KVM |
| Corosync | Cluster communication engine | Proxmox 成員通訊與 quorum 相關元件 |
| pmxcfs | Proxmox Cluster File System | 分散式集群配置檔系統 |
| QDevice | Quorum Device | 支援的外部仲裁裝置；不是 VM 運算備援 |
| vCenter | VMware 集中管理平台 | 管理 ESXi 及叢集配置 |
| DRS | Distributed Resource Scheduler | 依資源與規則協助 VM placement/遷移 |
| vMotion | 即時遷移技術 | 符合相容性條件時搬移運行 VM |
| Admission Control | 容量准入控制 | 保留故障後資源的 HA 政策 |

## 2. 參考拓撲
```mermaid
flowchart TD
  M["Proxmox UI/API or vCenter"] --> A["Host A"]
  M --> B["Host B"]
  M --> C["Host C"]
  A <-->|Cluster communication| B
  B <-->|Cluster communication| C
  A --> S["Shared or replicated storage"]
  B --> S
  C --> S
  A --> V1["VM workload"]
  B --> V2["VM workload"]
  C --> V3["Reserved failover capacity"]
```

管理、cluster heartbeat、storage、VM traffic 可依設計分開 VLAN/NIC，避免故障互相影響。儲存若共用單一故障點，三台計算節點也不代表 HA。VM 反親和性要映射至實體 host/rack。HA 故障重啟不等同即時遷移或應用零停機。

## 3. Proxmox 建置順序
在三台專用、可重建的 Lab 主機／VM 安裝相容版本 Proxmox VE；確認固定 IP、唯一 hostname、DNS、NTP、支援的硬體與網路，準備獨立備份。Nested virtualization（巢狀虛擬化）是否可用依外層平台。加入節點前確認沒有既有 guest 及需要保留的本機集群配置；加入叢集會覆蓋部分配置。僅使用全新隔離 Lab，以下具名命令不應直接套用正式環境。

```bash
# 在 Lab node A，確認為全新獨立主機
pvecm create handbook-lab
pvecm status
# 在新且無 guest 的 Lab node B/C：以 node A 實際管理 IP 取代示例
# pvecm add 192.0.2.10
# 加入後在授權集群節點驗證
pvecm nodes
pvecm status
ha-manager status
pvesm status
```

三節點投票正常才進一步設計 HA group/規則（依版本）、儲存、VM placement、fencing/watchdog 與獨立備份。兩節點 QDevice 設計需依官方支援配置，不能假設外部見證可以提供第三台 VM 的容量。不要任意執行 pvecm expected 1 或刪除成員來解除 quorum 問題。

## 4. vSphere 實作流程
1. 部署相容 vCenter/ESXi、確認授權與版本矩陣；建立 Datacenter/Cluster。
2. 加入全新核准 ESXi，配置 management、vMotion、storage、VM network 與支援的 datastore。
3. 配置 vSphere HA、Admission Control、DRS（依授權）、EVC（Enhanced vMotion Compatibility，CPU 相容性基線）與反親和規則。
4. 先建立測試 VM，驗證虛擬網路、datastore、備份、vMotion 及故障後容量。
5. 進入維護模式前確認 VM 可遷移、目標 datastore/host、HA capacity 及儲存疏散策略；不要為使維護通過就停用 Admission Control。

PowerCLI（需已授權連線到測試 vCenter 且安裝 VMware PowerCLI）唯讀例：
```powershell
Get-Cluster | Select-Object Name,HAEnabled,DrsEnabled
Get-VMHost | Select-Object Name,ConnectionState,PowerState
Get-Datastore | Select-Object Name,CapacityGB,FreeSpaceGB
Get-VM | Select-Object Name,PowerState,VMHost
```

## 5. 維護 Runbook
先確認主機硬體健康、其上 VM、儲存、cluster status、故障後容量及維護窗口。以對應產品的維護/遷移流程疏散；核對無業務 guest 留置後才更新韌體、kernel、ESXi 或重啟。恢復後核對 membership、HA、datastore、網路、VM、業務；再處理下一台。Live migration 不能保證所有 VM/設備都支援，PCI passthrough、local storage、CPU 相容性及延遲要單獨檢查。

| 症狀 | 優先證據 |
|---|---|
| Proxmox 節點失聯 | pvecm status、Corosync link、時間、網路 |
| VM 不能遷移 | 目標資源、儲存、CPU/裝置相容性、鎖 |
| vSphere 維護阻塞 | DRS、HA Admission Control、vSAN evacuation、VM 約束 |
| datastore 延遲 | storage paths、IOPS/latency、容量、網路 |
| 管理 UI 掛掉 | 管理元件、DNS、憑證、節點本身及服務依賴 |

延伸：[虛擬化與儲存](../01-foundations/virtualization-storage.md)、[機房與容量](../23-network-ops/datacenter-storage.md)。參考：[Proxmox Cluster Manager](https://pve.proxmox.com/pve-docs/chapter-pvecm.html)、[Broadcom vSphere cluster configuration API](https://developer.broadcom.com/xapis/virtual-infrastructure-json-api/latest/data-structures/ClusterConfigSpecEx/)。
