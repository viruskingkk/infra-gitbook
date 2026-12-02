# AWX：Operator、Inventory、Credentials 與 Job Template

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
