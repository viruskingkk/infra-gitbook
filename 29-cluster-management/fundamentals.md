# 集群管理入門：Cluster、Quorum、HA、Fencing 與故障域

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 集群與主機群有什麼不同？
單機故障可能造成服務中斷。Cluster（叢集／集群）是多個節點協作提供特定能力的系統，例如 Kubernetes、Proxmox、etcd 或資料庫叢集。Fleet（主機群）則可以是彼此獨立的上千台 VM、實體主機或設備，使用 AWX 管理不代表它們共同選主或共享狀態。

| 名詞 | 英文全名／中文 | 白話例子 |
|---|---|---|
| Node | 節點 | 一台 VM、實體機或特定集群成員 |
| Membership | 成員資格 | 系統認得哪些節點屬於此叢集 |
| Heartbeat | 心跳 | 週期性訊號，協助偵測節點異常；逾時不證明對方已關機 |
| Quorum | 法定票數／仲裁門檻 | 多數派投票模型需取得足夠票數 |
| Consensus | 共識 | 節點對狀態變更達成協議 |
| Leader | 領導者 | 某些協定中負責協調寫入或決策 |
| Fencing | 隔離 | 確保故障節點不能繼續存取受保護資源 |
| STONITH | Shoot The Other Node In The Head | Pacemaker 常見的節點隔離概念 |
| Split-brain | 腦裂 | 不同分區都以為自己有寫入權 |
| Failure domain | 故障域 | 共用電源、宿主機、機櫃或 AZ 的故障範圍 |
| HA | High Availability，高可用 | 降低中斷，而非保證零中斷 |
| DR | Disaster Recovery，災難復原 | 大規模故障後依計畫恢復 |
| Witness | 見證者 | 部分系統用於仲裁的額外投票機制，不必然保存業務資料 |

## 2. 集群分類與責任
| 類別 | 例子 | 首要健康條件 |
|---|---|---|
| 虛擬化 | Proxmox、vSphere | 宿主、管理、VM 可用、儲存與 HA 策略 |
| 容器 | Kubernetes | API、etcd、Node、Workload、CNI/CSI |
| 共識 | etcd | 多數成員可協調與持久化 |
| 儲存 | Ceph | MON quorum、OSD、PG、容量及資料冗餘 |
| DB/MQ | PostgreSQL、Redis、Kafka 等 | 寫入權、複寫、業務一致性 |
| 服務 HA | Pacemaker、Windows Failover Cluster | 資源、仲裁、隔離及應用驗收 |
| Fleet 管理 | AWX、Ansible、Jenkins | 清冊、權限、批次結果及可追溯性 |

```mermaid
flowchart TD
  M["Management plane: inventory / policy / audit"] --> C["Cluster A: control plane"]
  M --> D["Cluster B: control plane"]
  M --> F["Independent hosts: fleet"]
  C --> N1["Node / workload"]
  C --> N2["Node / workload"]
  D --> S["DB / storage / MQ"]
  N1 -.-> O["Monitoring and business probes"]
  N2 -.-> O
  S -.-> O
  F -.-> O
```

管理平面不等於服務資料路徑；集中控制台掛掉後，既有工作負載是否持續運作，需依各產品及依賴驗證。

## 3. Quorum 怎麼算？
以下只適用固定 N 個、每個一票、簡單多數模型（如典型 Raft voting members），不套用到所有產品的動態仲裁、加權投票或見證者模式。

門檻 = floor(N/2)+1；可失去的票數 = N - 門檻。

| Voting members | 多數門檻 | 可容許票數失效 |
|---:|---:|---:|
| 1 | 1 | 0 |
| 2 | 2 | 0 |
| 3 | 2 | 1 |
| 4 | 3 | 1 |
| 5 | 3 | 2 |
| 7 | 4 | 3 |

三個節點若網路分割成 2+1，多數分區可依協定運作，單節點分區不能自行假定擁有寫入權。多數票可用只是必要條件之一，仍須檢查 leader、磁碟、網路與複寫狀態。不得為恢復服務而任意降低 quorum 或停用 fencing。

## 4. 故障域與容量
假設 6 台 32 vCPU / 128 GiB 主機分三個機櫃，每櫃 2 台。總 CPU 192、RAM 768 GiB；失去最大機櫃後剩 CPU 128、RAM 512。若限制故障後用量為 80%，可規劃 CPU 約 102.4 vCPU、RAM 409.6 GiB（尚未扣除 OS、管理元件、資源預留及 placement 限制）。若負載需 120 vCPU，正常看似有餘裕，整櫃失效後卻超過設計目標。

不要將 CPU 與 RAM 總和視為一定可排程：單台 VM 規格、NUMA、磁碟 IOPS、網路、反親和性（Anti-affinity，避免副本集中）都可能限制遷移。使用 [容量與仲裁 Lab](lab.md) 練習。

## 5. 日常驗收四層
1. 成員與仲裁：節點、角色、quorum 是否符合預期。
2. 資料與儲存：複寫、延遲、資料完整性及備份。
3. 網路與容量：可達性、路由、負載、故障後餘裕。
4. 業務：合成交易、端到端 HTTP、資料查詢與告警。

不能單憑綠色 Dashboard 宣稱服務可用。相關：[HA 與 LB](../01-foundations/network-ha-lb.md)、[備份與 DR](../04-reliability/backup-dr.md)、[混合雲專線](../20-cloud/hybrid-network.md)。參考：[etcd failure modes](https://etcd.io/docs/v3.6/op-guide/failures/)。
