# AWX 千台主機治理與批次安全

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| AWX | AWX | Ansible 自動化的 Web/API、權限及任務治理平台。 | Job Template、Inventory、Audit。 |
| Inventory | Ansible inventory | 清冊；定義受管主機與分組。 | 按環境及故障域分批。 |
| Playbook | Ansible playbook | 以 YAML 定義自動化任務的檔案。 | 主機巡檢。 |
| Job Template | Job template | AWX 可重複執行的工作配置。 | 限定 playbook、清冊與憑證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


## 我的實績

過去自行建立 AWX，集中管理千台以上 EC2 與地端主機。以 Inventory 分群及批次執行腳本，將一項原先需 1～2 天的人工操作縮短至約 30 分鐘。這不是完整 OS Patch 的工時承諾。

```mermaid
graph TD
  G[Git - Playbooks] --> A[AWX Controller]
  C[CMDB / Inventory] --> A
  J[Jenkins workflow] --> A
  A --> E[Execution Groups]
  E --> L[Linux / Windows]
  E --> N[Network devices]
```

## 建議分工

Ansible 負責自動化邏輯，AWX 管理 Job Template、權限、清冊、憑證及執行紀錄，Jenkins 用於跨系統流程編排。日常維運不必一律經過 Jenkins；可讓 AWX 提供授權操作入口。

以下 Playbook 僅用於測試群組，示範分批唯讀檢查；不進行 OS 修補。

```yaml
- name: Read-only host health check
  hosts: lab_linux
  gather_facts: false
  serial: 5
  any_errors_fatal: true
  tasks:
    - name: Read uptime
      ansible.builtin.command: uptime
      changed_when: false
    - name: Check disk filesystem
      ansible.builtin.command: df -h
      changed_when: false
```

正式高風險作業需定義 canary、依故障域分批、容量限制、停止門檻、復原方式及業務驗證。Windows 和網路設備使用各自支援的連線方法與模組。

## 衡量成效

納管率＝已納管資產／應納管資產；配置合規率＝符合基線／已檢查資產。區分完成、失敗、跳過、不可達及未驗證，不把未執行計入成功。
