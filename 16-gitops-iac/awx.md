# AWX：Operator、Inventory、Credentials 與 Job Template

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| AWX | AWX | Ansible 自動化的 Web/API、權限及任務治理平台。 | Job Template、Inventory、Audit。 |
| Operator | Kubernetes Operator | 以控制器封裝應用維運知識的部署模式。 | 自動管理 DB 拓撲，仍需驗收。 |
| Inventory | Ansible inventory | 清冊；定義受管主機與分組。 | 按環境及故障域分批。 |
| Job Template | Job template | AWX 可重複執行的工作配置。 | 限定 playbook、清冊與憑證。 |
| API | Application Programming Interface | 應用程式介面；定義系統間的呼叫方式。 | CLI 或自動化呼叫雲端 API。 |
| Audit | Audit | 稽核；記錄並查核誰在何時做了什麼。 | 審核正式環境部署紀錄。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Node | Node | Kubernetes 工作節點或叢集節點。 | 實體機或 VM。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| PVC | PersistentVolumeClaim | 持久卷申請；工作負載提出的儲存需求。 | 由 StorageClass 或既有 PV 提供。 |
| CR | Custom Resource | 依自訂 API 定義建立的資源實例。 | 資料庫叢集的宣告式設定。 |
| RBAC | Role-Based Access Control | 角色型存取控制；將權限依角色分配。 | 只允許 CI 在特定 namespace 部署。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Ansible 的 Web/API 治理入口。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

AWX 集中管理 inventory、憑證、template、RBAC、workflow 與 job logs。開源專案狀態與版本相容性須查證。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Git project + Inventory"]
  N1["Job Template"]
  N2["Execution environment"]
  N3["Hosts"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依 AWX Operator 官方 release 文件在 Lab K8s 安裝 operator，建立 AWX CR；確認 PostgreSQL/PVC、service 與 admin secret。不要把不相容的 legacy docker-compose 安裝法用於新版。

### 操作指令／查詢範例

```bash
kubectl get pods -n awx
kubectl get awx -n awx
kubectl get svc -n awx
```

## 4. 怎麼知道成功？

登入後新增 Lab inventory、唯讀 project 與 job template；以低權限角色執行，核對結果與 audit。

## 5. Kubernetes／容器部署方法

AWX Operator 管理服務部署及升級；設定 execution environments、instance groups、credentials、backup/restore、network access。

## 6. 維護、調校與排障

控制 forks、serial、concurrency、job timeout、execution node 資源；按故障域分批，避免集中一次變更所有主機。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://ansible.readthedocs.io/projects/awx-operator/en/latest/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 互動動畫與故障演練

### AWX 千台主機批次治理

![AWX 千台主機批次治理](../.gitbook/assets/lab-awx.svg)

[開啟互動播放器：AWX 千台主機批次治理](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#awx) · [完整動畫課程索引](../31-interactive-labs/README.md)

**觀察重點：** Canary 失敗超過停損門檻：中止後續批次，檢查主機與 Playbook，不自動全量重跑。
