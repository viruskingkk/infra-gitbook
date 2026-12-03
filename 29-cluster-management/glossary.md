# 集群管理專業名詞索引與常見混淆

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

閱讀集群文章時，先看本文及原有 [IT 技術名詞總索引](../28-glossary/README.md)。以下為本專章常用名詞與實務語境；部分與原索引重疊，目的為集中查找，不重複計入原索引 417 詞條。

| 名詞 | 英文全名／中文 | 白話用途與例子 |
|---|---|---|
| Fleet | 主機群 | 千台主機集中治理，不代表共享共識 |
| Cluster | 集群／叢集 | 多節點協作提供特定服務 |
| Quorum | 法定票數 | 固定三票模型至少兩票 |
| Consensus | 共識 | 節點同意共同狀態 |
| Witness | 見證者 | 參與某些產品仲裁，不等於運算備援 |
| Fencing | 隔離 | 阻止舊 writer 繼續存取資源 |
| Split-brain | 腦裂 | 兩側都以為自己有寫入權 |
| STONITH | Shoot The Other Node In The Head | Pacemaker 的節點 fencing 概念 |
| Failure domain | 故障域 | 同一 host、rack、AZ 可能同時失效 |
| SPOF | Single Point of Failure，單點故障 | 唯一的交換器或儲存依賴 |
| N+1 | 額外一份備援容量 | 先定義單位：主機或機櫃 |
| Headroom | 餘裕 | 保留尖峰、維護與失效資源 |
| DRS | Distributed Resource Scheduler | VMware 資源調度與遷移 |
| EVC | Enhanced vMotion Compatibility | CPU 相容性基線 |
| QDevice | Quorum Device | Proxmox 支援的外部仲裁裝置 |
| Corosync | Cluster communication engine | 成員通訊及仲裁相關元件 |
| PDB | Pod Disruption Budget | 限制適用的自願 Pod 中斷 |
| CP | Control Plane | 控制平面，不是所有資料面 |
| Learner | 非投票學習成員 | Raft 類系統中同步狀態但不投票 |
| MON | Ceph Monitor | 集群 map 與仲裁 |
| OSD | Object Storage Daemon | Ceph 資料儲存 |
| PG | Placement Group | Ceph 資料放置分組 |
| FTT | Failures To Tolerate | vSAN 儲存政策的故障容忍條件 |
| WSFC | Windows Server Failover Clustering | Windows 角色故障移轉 |
| CSV | Cluster Shared Volumes | Windows 集群共用儲存；也可指逗號分隔檔案 |
| CMDB | Configuration Management Database | 組態及資產、依賴清冊 |
| Blast radius | 影響範圍 | 一次變更可能造成的受影響範圍 |
| Canary | 小批先行 | 先驗證少數代表性節點 |
| Drain | 疏散 | K8s 遷離 Pod；其他平台操作不同 |
| Failover/Failback | 故障切換／回切 | 回切必須驗證原端安全 |
| RTO/RPO | Recovery Time/Point Objective | 復原時間／資料復原點目標 |

**常見混淆：** Cluster 不等於 Fleet；Quorum 不等於容量；HA 不等於 Backup；Live migration 不等於故障後零停機；PDB 不等於防止物理機故障；管理控制台正常不等於所有業務健康。
