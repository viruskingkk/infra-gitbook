# Infra：實體、虛擬化、網路及儲存基礎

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
