# etcd 與分散式共識：成員、Leader、Snapshot 與 Quorum 復原

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 核心名詞
| 名詞 | 中文 | 功能 |
|---|---|---|
| Raft | 共識協定 | 以 leader 及多數票協調提交狀態 |
| Member | 成員 | etcd 叢集成員；learner 不參與投票 |
| Term | 任期 | Raft 選舉世代 |
| Revision | 修訂版本 | etcd key-value 更新的邏輯版本 |
| Snapshot | 快照 | 可供還原的資料庫狀態 |
| Compaction | 壓縮歷史 | 移除舊 revision 的可查詢歷史 |
| Defragmentation | 碎片整理 | 回收 backend DB 未使用空間；可能影響成員服務 |

## 2. 三節點 vs 五節點
```mermaid
flowchart LR
  C["API server / etcd client"] --> L["Leader"]
  L -->|Log replication| F1["Follower A"]
  L -->|Log replication| F2["Follower B"]
  F1 -->|ack| L
  F2 -->|ack| L
  L --> S["Authorized snapshot backup"]
```

三票需要二票，多數故障時不應強制建立兩個獨立可寫集群。五票可失去兩票，但跨 WAN RTT 及磁碟 fsync 會影響共識提交；不必為了「節點越多越好」而跨遠距站點。確切部署依延遲、故障域與產品支援。

## 3. 唯讀巡檢
在已安裝與 server 相容的 etcdctl 的授權 Lab，用實際 endpoints 與 TLS 憑證路徑替代示例，不公開憑證。
```bash
export ETCDCTL_API=3
export ETCDCTL_ENDPOINTS=https://etcd-a.lab.example:2379,https://etcd-b.lab.example:2379,https://etcd-c.lab.example:2379
export ETCDCTL_CACERT=/path/to/lab/ca.crt
export ETCDCTL_CERT=/path/to/lab/client.crt
export ETCDCTL_KEY=/path/to/lab/client.key
etcdctl endpoint status --write-out=table
etcdctl endpoint health
etcdctl member list --write-out=table
etcdctl alarm list
```

核對 leader、各 endpoint 健康、DB size、Raft applied index 差距、alarm、磁碟延遲、peer RTT。endpoint health 會嘗試提交健康檢測，非完全無操作；須用核准身份與環境。若成員離線先修網路、磁碟、時間與 TLS；有 quorum 才按官方流程一次變更一個 member，learner 升級及故障替換需核對版本。不要直接複製仍在運行的 data dir 作為一般備份。

## 4. Snapshot 與還原策略
對單一健康 endpoint 執行（獲准備份身份、權限 0700 的目錄）：
```bash
umask 077
etcdctl --endpoints=https://etcd-a.lab.example:2379 snapshot save snapshot.db
etcdutl snapshot status snapshot.db --write-out=table
sha256sum snapshot.db > snapshot.db.sha256
sha256sum -c snapshot.db.sha256
```

快照可能含 Kubernetes Secret，必須加密、限權及獨立保存。雜湊一致不能證明可還原。etcdutl restore 需依版本建立隔離新成員及新 data dir，避免同舊叢集混接。對 Kubernetes watch cache 的復原需按官方文件處理 revision bump/mark-compacted 與 API server 重連。託管 K8s 不一定開放 etcd 直接備份。完整控制平面復原也需 PKI、配置與 workload PV/DB 獨立備份。

## 5. 告警與停止條件
| 證據 | 處理方向 |
|---|---|
| 無 leader | 核對 quorum、peer 網路、磁碟延遲 |
| DB quota alarm | 檢查 DB size、歷史、版本適用 maintenance |
| 快照失敗 | 檢查權限、endpoint、磁碟空間及 TLS |
| 多數成員永久失效 | 啟動核准 DR，隔離舊集群，按快照復原 |

不可隨意 force-new-cluster、停用 TLS 或刪除 WAL。官方：[etcd recovery](https://etcd.io/docs/v3.6/op-guide/recovery/)、[failure modes](https://etcd.io/docs/v3.6/op-guide/failures/)。本篇配置及復原流程尚未實機驗證。
