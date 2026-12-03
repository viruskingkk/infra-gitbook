# 大型主機群管理：CMDB、AWX、Ansible 與千台主機批次治理

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 新人先懂的名詞
| 名詞 | 英文／中文 | 用途 |
|---|---|---|
| Fleet | 主機群 | 集中管理大量獨立或集群成員 |
| CMDB | Configuration Management Database，組態管理資料庫 | 資產、服務、依賴與責任人 |
| Inventory | 清冊 | 自動化目標及群組 |
| Idempotency | 冪等性 | 重跑不應帶來非預期額外變更 |
| Canary | 金絲雀／小批先行 | 先用少量目標驗證 |
| Blast radius | 影響範圍 | 單次錯誤可能波及的服務或資產 |
| Forks | Ansible 並行工作數 | 控制同時執行的工作量 |
| Serial | 批次大小 | 控制同一 play 的處理批次 |

## 2. 企業架構
```mermaid
flowchart LR
  I["CMDB / Cloud inventory"] --> A["AWX inventory"]
  G["Git: reviewed playbooks"] --> J["Job template / approval"]
  A --> J
  J --> E["Execution environment"]
  E --> C["Canary group"]
  C --> V{"Health check"}
  V -->|pass| B["Batches by service / failure domain"]
  V -->|fail| S["Stop and investigate"]
  B --> R["Audit / result reconciliation"]
```

CMDB 需有 hostname、資產 ID、env、site、rack、cluster、service、owner、OS、版本、維護窗口、管理通道、生命週期。不要在公用 Git 放真實 IP、密碼或完整清冊。Inventory 由 CMDB／雲端 API 生成並經審查，密碼放 AWX Credentials 或核准 secret manager。

## 3. 分組與控制面
假設 1,000 台主機：DEV 100、Stage 200、Prod 700。Prod 再依 IDC、機櫃、集群與服務分組。不可只以 hostname 字母排序分批，否則同一 quorum 或服務的所有副本可能一起停機。Canary 必須代表目標 OS/版本/故障域。Jenkins 或 GitLab CI 可負責審核與觸發 AWX；AWX 負責 inventory、憑證、RBAC、執行、job log。避免 pipeline 拿到通用 root key。

## 4. 可直接使用的唯讀 Lab
下載 [inventory.ini](https://github.com/viruskingkk/infra-gitbook/blob/main/29-cluster-management/examples/inventory.ini)、[health.yml](https://github.com/viruskingkk/infra-gitbook/blob/main/29-cluster-management/examples/health.yml) 到本機。預設唯一目標是 localhost，不聯絡外部主機。
```bash
python3 -m venv .venv
. .venv/bin/activate
python -m pip install ansible-core
ansible-inventory -i inventory.ini --graph
ansible-playbook -i inventory.ini health.yml --syntax-check
ansible-playbook -i inventory.ini health.yml --limit lab
```

Playbook 查 uptime 與磁碟、記錄結果；serial=2、any_errors_fatal=true 只是教學展示，不代表實際只有一台的 Lab 能驗證批次停止。正式應在 AWX 設定 project 固定 revision、專用 inventory、限縮 credential、job timeout、execution environment、RBAC 與審批；避免未審查的 extra vars 修改任意目標。

## 5. 批次策略
假設 1,000 台唯讀巡檢，每台平均 12 秒，20 台同時執行，理論執行下限約 600 秒（不含 SSH 初始化、長尾、回傳及排程）。修改型作業另依每個服務可停機數、集群 quorum、維護窗口設計，不能套用巡檢並行度。一次變更先小批、觀察，再逐批擴大。每一批須有事前檢查、作業、事後檢查、等待穩定及停止條件。

| 結果 | 狀態與後續 |
|---|---|
| success | 指令及健康檢查皆達標 |
| failed | 保留錯誤、停止擴大影響 |
| unreachable | 未能確認，不可視為成功 |
| skipped | 未執行，需說明原因 |
| not attempted | 停損後剩餘未執行目標 |

Ansible any_errors_fatal 可使未處理的任務錯誤在當前批次完成該任務後阻止後續 play 執行；並非立即取消已發出的所有操作，也不是自動回滾。對 unreachable、失敗條件與業務驗收需獨立設計。主機清冊與結果應以預定目標數對帳。

## 6. Patch 與安全治理
盤點版本、EOL（End of Life，生命週期終止）、CVE（Common Vulnerabilities and Exposures，公開漏洞識別）、例外、快照／備份、應用相容性；每批先 drain/移出流量或遷移 VM，再修補及驗證。不能以 reboot 一次完成所有角色，不能用 snapshot 代替 DB 一致性備份。保留變更工單、job id、發起人、核准人、版本、前後結果及回復紀錄。

延伸：[AWX 千台主機治理案例](../03-automation/awx-fleet.md)、[AWX 操作](../16-gitops-iac/awx.md)、[Ansible](../16-gitops-iac/ansible.md)。官方：[Ansible execution strategies](https://docs.ansible.com/projects/ansible/latest/playbooks_strategies.html)。Lab 尚未執行 Ansible。
