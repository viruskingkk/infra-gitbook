# 基礎架構、作業系統與可靠性｜名詞解說

每項保留英文常用名稱，提供中文白話解釋與實務例子。縮寫可能在不同產品有不同意思，請按文章語境閱讀。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 實際例子或注意事項 |
| --- | --- | --- | --- |
| Infra | Infrastructure | 基礎架構；提供運算、網路、儲存等服務底座。 | 例如管理 VM、機房與雲端資源。 |
| OPS | Operations | 維運；維持服務正常運作的日常工作。 | 巡檢、值班、變更及事故處理。 |
| DevOps | Development and Operations | 整合開發與維運的協作與交付方式，不是單一工具。 | 透過 CI/CD 減少人工發布。 |
| SRE | Site Reliability Engineering | 網站可靠性工程；以軟體工程方法提升服務可靠性。 | 用 SLO 衡量使用者體驗。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| RTO | Recovery Time Objective | 復原時間目標；服務允許中斷多久。 | 例如希望 15 分鐘內恢復，並非實測結果。 |
| RPO | Recovery Point Objective | 復原點目標；可接受回復點與故障時間的差距。 | 5 分鐘 RPO 代表可接受至多約 5 分鐘的資料遺失窗口。 |
| SLI | Service Level Indicator | 服務水準指標；實際量測的可靠性數值。 | 有效請求成功率。 |
| SLO | Service Level Objective | 服務水準目標；對 SLI 設定的內部目標。 | 月成功率 99.9%。 |
| SLA | Service Level Agreement | 服務水準協議；與客戶約定的承諾及條件。 | 違約可能有補償，依合約。 |
| Error Budget | Error Budget | 錯誤預算；在 SLO 內容許的失敗量。 | 99.9% 請求型 SLO 容許 0.1% 有效請求失敗。 |
| MTTR | Mean Time to Recovery / Repair | 平均復原或修復時間；需先定義計算起訖。 | 統計多次事故，不將單次成果當平均值。 |
| RCA | Root Cause Analysis | 根因分析；從證據找出問題及改善措施。 | 事故復原後檢討，而非追究個人。 |
| Runbook | Runbook | 操作手冊；記載症狀、步驟、驗收與回復方法。 | 值班人員依手冊處理告警。 |
| SOP | Standard Operating Procedure | 標準作業程序；定義重複工作的一致流程。 | 主機更新及驗收。 |
| IDC | Internet Data Center | 資料中心／機房；集中放置伺服器及網路設備的場所。 | 台灣地端機房。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| Hypervisor | Hypervisor | 虛擬機監控器；負責分配實體硬體資源給 VM。 | ESXi、KVM。 |
| RAID | Redundant Array of Independent Disks | 磁碟陣列；組合磁碟以取得效能或容錯，依等級而異。 | RAID 1 鏡像；RAID 0 無容錯，均非備份。 |
| SAN | Storage Area Network | 儲存區域網路；通常提供區塊儲存。 | iSCSI 或 Fibre Channel LUN。 |
| NAS | Network Attached Storage | 網路附加儲存；透過網路提供檔案共享。 | NFS、SMB。 |
| NFS | Network File System | 網路檔案系統；讓主機掛載遠端檔案目錄。 | Linux 共用檔案。 |
| SMB | Server Message Block | 檔案與印表機共享協定。 | Windows 共享資料夾。 |
| IOPS | Input/Output Operations per Second | 每秒 I/O 操作數；衡量儲存工作量。 | 需搭配區塊大小及延遲。 |
| I/O | Input / Output | 輸入輸出；例如磁碟讀寫及網路傳輸。 | 磁碟延遲可能拖慢 DB。 |
| CPU | Central Processing Unit | 中央處理器；執行程式指令。 | 高 CPU 需找出實際程序。 |
| RAM | Random Access Memory | 隨機存取記憶體；執行中的程式與資料暫存。 | 不足時可能觸發 OOM。 |
| OOM | Out of Memory | 記憶體不足；核心或容器限制可能導致程序被終止。 | 查 OOMKilled 與 kernel log。 |
| Load average | Load average | Linux 一段時間內 runnable 與部分不可中斷等待工作量的平均。 | 高 load 不一定是 CPU 高。 |
| inode | Index node | 檔案系統記錄檔案中繼資料的結構。 | 大量小檔案可耗盡 inode，即使仍有磁碟容量。 |
| cgroup | Control group | Linux 核心管理程序群組資源的機制。 | 容器 CPU、記憶體限制。 |
| NUMA | Non-Uniform Memory Access | 非均勻記憶體存取架構；不同 CPU 存取不同記憶體區域的延遲可能不同。 | 大型資料庫與多 socket 主機調校。 |
| PSI | Pressure Stall Information | Linux 壓力停滯資訊；衡量工作因 CPU、記憶體或 I/O 資源而等待。 | 查看 /proc/pressure。 |
| systemd | systemd | Linux 服務與系統管理元件。 | systemctl 查服務、journalctl 查日誌。 |
| Kernel | Kernel | 作業系統核心；管理 CPU、記憶體、裝置及網路。 | sysctl 調整部分核心參數，需先驗證。 |
| Canary | Canary release | 金絲雀發布；先讓小部分工作負載或流量使用新版本。 | 驗證正常才擴大。 |
| Rollback | Rollback | 回滾；將版本或配置回到已知可用狀態。 | 應用回滾不等於資料庫回復。 |
| Failover | Failover | 故障切換；服務從故障節點轉到備援。 | 主 DB 故障後提升合格 standby。 |
| Failback | Failback | 回切；將服務安全切回原本或指定主路徑。 | 專線恢復後先驗證路由。 |
| Fencing | Fencing | 隔離故障或舊主節點，防止其繼續寫入。 | DB 選主時避免雙主寫入。 |
| Quorum | Quorum | 法定人數；分散式系統做決策所需的足夠投票。 | 三投票成員通常需至少兩票，依協定。 |
| Split-brain | Split-brain | 腦裂；不同節點各自認為自己有主控權。 | 雙 DB writer 可能造成資料不一致。 |
| Snapshot | Snapshot | 快照；保存某時間點的資料或資源狀態。 | 與來源同故障域的快照不一定是獨立備份。 |
| Smoke Test | Smoke Test | 冒煙測試；快速確認部署後核心功能可用。 | HTTP 200 加上關鍵交易驗證。 |
| PoC | Proof of Concept | 概念驗證；用小規模測試確認技術可行性。 | 在採購專線前先驗證需求。 |

[回到技術名詞索引](README.md)
