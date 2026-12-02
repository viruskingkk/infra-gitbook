# Ansible：Inventory、Playbook、Role 與冪等

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Inventory | Ansible inventory | 清冊；定義受管主機與分組。 | 按環境及故障域分批。 |
| Playbook | Ansible playbook | 以 YAML 定義自動化任務的檔案。 | 主機巡檢。 |
| Role | Role | 依語境為 Ansible 任務組織單位或權限角色。 | Ansible role 重用配置，IAM role 控制存取。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| AWX | AWX | Ansible 自動化的 Web/API、權限及任務治理平台。 | Job Template、Inventory、Audit。 |
| Execution Environment | Execution environment | Ansible 執行環境；封裝自動化所需依賴。 | 避免各執行節點版本不一致。 |
| API | Application Programming Interface | 應用程式介面；定義系統間的呼叫方式。 | CLI 或自動化呼叫雲端 API。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Agentless 配置管理與批次操作。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Ansible 以 inventory 定義主機，module 實作任務；冪等表示重複執行不應產生額外不必要變更。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Inventory"]
  N1["Playbook / Role"]
  N2["SSH / WinRM"]
  N3["Hosts"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

在 Lab 建立 Python venv，依官方文件安裝 ansible-core。以下使用 localhost connection，不修改系統。

**完整可複製練習配置：** [開啟 Lab](../19-labs/ci-iac.md)。

### 操作指令／查詢範例

```bash
python3 -m venv .venv
. .venv/bin/activate
python -m pip install ansible-core
ansible localhost -i localhost, -c local -m ansible.builtin.ping
```

## 4. 怎麼知道成功？

回傳 pong；這是 Ansible module，不是 ICMP ping。再使用下方唯讀 playbook。

## 5. Kubernetes／容器部署方法

Ansible 可管理 K8s API（需相應 collection/SDK），不必將每個 host 裝 agent。AWX execution environment 管理依賴。

## 6. 維護、調校與排障

優先 module 而非 shell；serial、check mode/diff（模組支援時）、vault/secret manager、inventory group、failure stop。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.ansible.com/ansible/latest/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
