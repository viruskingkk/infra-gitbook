# 集群維運 Runbook：巡檢、維護、擴容、監控、升級與事故管理

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 名詞備註
| 名詞 | 全名／中文 | 解說 |
|---|---|---|
| Runbook | 操作手冊 | 已核准可重複執行的程序 |
| SLO | Service Level Objective | 服務品質目標 |
| RCA | Root Cause Analysis | 根因分析 |
| RTO/RPO | Recovery Time/Point Objective | 復原時間／資料恢復點目標 |
| Headroom | 容量餘裕 | 故障、尖峰與維護保留資源 |
| N+1 | 額外一份容量 | 容許一個指定單位失效的設計，不保證所有故障情境 |

## 2. 巡檢與變更閉環
```mermaid
flowchart TD
  P["Inventory / baseline"] --> B["Backup and precheck"]
  B --> G{"Quorum + capacity + business healthy?"}
  G -->|No| X["NO-GO / incident"]
  G -->|Yes| C["Canary / single node or batch"]
  C --> V{"Post-check passed?"}
  V -->|No| X
  V -->|Yes| R["Observe / record"]
  R --> N{"More approved targets?"}
  N -->|Yes| B
  N -->|No| E["Close change and audit"]
```

| 頻率 | 檢查 | 通過條件依環境定義 |
|---|---|---|
| 每日 | cluster/member、API、儲存、業務、告警 | 無未處理的嚴重退化 |
| 每週 | 資源趨勢、版本漂移、錯誤、備份 | 有 owner、改善期限 |
| 每月 | IAM、patch、憑證、成本、容量 | 變更及例外受審 |
| 每季／依風險 | 還原、故障切換、異地 DR | 實測 RTO/RPO 與業務驗收 |

## 3. 標準作業 SOP
1. 開立工單：目標 cluster/node、服務、影響、版本、負責人、時間。
2. Pre-check：實際 membership、quorum、複寫、可遷移資源、PDB、storage、業務、備份還原。
3. GO/NO-GO：存在第二個故障域退化、容量不足、資料未同步、無復原路徑、身份不明，均先停止。
4. 維護：依產品 drain/migrate/standby，再作 patch 或硬體處理；禁止同時任意停多個 voting member。
5. Post-check：恢復節點、複寫、容量、業務、告警，觀察核准時間；不因節點 Up 就繼續。
6. 收尾：結果數量對帳、保留 job/工單/指標及例外、更新清冊與版本。

## 4. 監控與容量
| 監控面 | 範例 |
|---|---|
| 控制面 | quorum/leader、API error rate、latency、controller |
| 節點 | CPU、Memory、disk、NIC、溫度、CRC、OOM |
| 資料 | replica lag、PG、ISR、queue backlog、backup |
| 業務 | 成功率、P95/P99、交易一致性、synthetic probe |
| 變更 | rollout failure、job failed/unreachable、drift、憑證到期 |

若使用 node_exporter，可在 Prometheus 查 up{job="node"}（依實際 job label）；使用 inventory 補充預期 target 清冊，因 up 只涵蓋當前 scrape target，刪除 target 可能根本沒有 up=0。不要把 dashboard 沒資料當成正常。告警門檻需按基線與業務 SLO，避免全集群重複告警。

## 5. 故障案例：一台物理主機失聯
先查 OOB、機櫃電力、交換器、同機 VM/Pod、集群 quorum 與儲存。若失聯節點可能仍運行，不能直接啟用另一個 writer。先依產品 fencing 與核准事故流程判斷。若故障域仍在復原，避免再進行升級、重平衡、壓測等競爭性操作。保留時間線、症狀、影響、證據、止損、恢復、根因及追蹤項目；事故時間和資料損失以實測為準。

## 6. 可下載模板
[集群資產清冊 CSV](https://github.com/viruskingkk/infra-gitbook/blob/main/29-cluster-management/examples/cluster-inventory.csv) 與 [變更驗收 CSV](https://github.com/viruskingkk/infra-gitbook/blob/main/29-cluster-management/examples/change-checklist.csv)。預設 NOT_TESTED，沒有證據不得標 PASS。延伸：[事故應變](../04-reliability/incident-response.md)、[DR 演練](../26-practice/disaster-recovery-drill.md)。
