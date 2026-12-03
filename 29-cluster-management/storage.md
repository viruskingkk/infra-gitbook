# 儲存集群管理：Ceph、vSAN、分散式儲存與容量重建

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 儲存名詞
| 名詞 | 英文全名／中文 | 用途 |
|---|---|---|
| MON | Monitor | Ceph 集群 map、仲裁等 |
| MGR | Manager | 管理、統計與模組 |
| OSD | Object Storage Daemon | 管理資料儲存及複寫 |
| PG | Placement Group，放置群組 | 資料放置的邏輯分組 |
| CRUSH | Controlled Replication Under Scalable Hashing | 依拓撲與規則決定資料放置 |
| RBD | RADOS Block Device | Ceph 區塊儲存 |
| CephFS | Ceph File System | 分散式檔案系統 |
| RGW | RADOS Gateway | 物件儲存 API 閘道 |
| Recovery / Backfill | 復原／回填 | 故障或拓撲變化後同步資料 |
| vSAN | VMware vSAN | VMware 分散式儲存平台 |
| FTT | Failures To Tolerate | vSAN 儲存政策容許故障條件 |

## 2. 選型與架構
```mermaid
flowchart TD
  A["VM / Kubernetes / Object clients"] --> R["RBD / CephFS / RGW"]
  R --> O1["Host A: OSDs"]
  R --> O2["Host B: OSDs"]
  R --> O3["Host C: OSDs"]
  M["MON quorum / MGR"] -.-> O1
  M -.-> O2
  M -.-> O3
```

| 類型 | 適用 | 注意 |
|---|---|---|
| SAN/NAS | 已有企業集中儲存 | 控制器、交換器、路徑、備份與 SLA |
| Ceph | 跨節點區塊、檔案、物件儲存 | 磁碟、網路、CRUSH、重建容量 |
| vSAN | vSphere 整合儲存 | 相容硬體、授權、storage policy |
| K8s CSI（如 Longhorn、Ceph CSI） | Kubernetes 持久卷 | provisioner、volume topology、快照及資料冗餘 |

CSI 是介面，不代表底層必然具 HA。Ceph MON 有 quorum 並不等於所有 PG 可用；vSAN FTT 與 Ceph replication size 不是相同計算。

## 3. 建置與容量規劃
新建 Ceph Lab 使用官方支援 cephadm、相容 Linux、DNS/NTP、獨立網路及空白測試磁碟。依官方流程 bootstrap、加入 host、配置 MON/MGR、選擇專用 OSD、pool/CRUSH failure domain、client authentication；不要將有資料的 disk 交給自動掃描/初始化。建立 pool 前核對 size/min_size、故障域與性能；vSAN 依版本選磁碟架構、storage policy、health/precheck，避免複製 Ceph 命令。

假設 6 台主機，每台 4 顆 4 TB 磁碟，總 raw 96 TB。三副本理論容量 32 TB（未扣 metadata、保留空間及重建需求）。失去一台後 raw 80 TB；若仍維持三副本及 75% 故障後 raw 使用目標，理論使用者資料上限 80×0.75/3=20 TB。實際需檢查最大 failure domain、CRUSH placement、OSD 容量不均、min_size、IOPS、網路及重建時間。單一 96 TB 數值不足以評估。

## 4. Ceph 唯讀巡檢
```bash
ceph -s
ceph health detail
ceph df
ceph osd tree
ceph osd df tree
ceph pg stat
ceph quorum_status --format json-pretty
ceph osd perf
```

需要授權 Ceph CLI 與對應 client caps。OSD up/down 表示程序運行狀態；in/out 表示是否參與資料放置。active+clean 是常見正常 PG 狀態；degraded/undersized、inactive/stale 的影響不同，需依 health detail 與官方說明處理。監測 recovery/backfill、磁碟延遲、slow ops、nearfull/backfillfull/full。

## 5. 維護與故障處理
先確認沒有其他故障、pool 剩餘冗餘及容量，使用適用的 cephadm host maintenance precheck，逐台維護，等資料和業務恢復才繼續。不使用 --force 強行跳過檢查；不將 noout 當永久設定，不為讓 dashboard 變綠降低 min_size。vSAN 依版本維護模式選資料遷移策略，核對物件健康與政策相容性，不任意移除磁碟。

備份應存於獨立故障域，驗證 VM、DB 一致性及完整還原。參考：[Ceph 監控](https://docs.ceph.com/en/squid/rados/operations/monitoring/) · [cephadm host management](https://docs.ceph.com/en/squid/cephadm/host-management/) · [機房儲存](../23-network-ops/datacenter-storage.md)。本篇未初始化磁碟或建立實際儲存叢集。
