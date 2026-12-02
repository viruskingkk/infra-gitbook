# Drone CI：Pipeline、Runner 與 Git 整合

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Runner | Runner | 執行 CI jobs 的程式或執行環境。 | GitLab Runner、GitHub Actions runner。 |
| Pipeline | Pipeline | 工作流水線；依條件執行一系列任務。 | GitLab validate→deploy。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| Webhook | Webhook | 事件發生時由服務主動呼叫指定 HTTP endpoint。 | Git push 觸發 CI。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| OAuth | OAuth 2.0 | 授權框架；讓應用取得受限資源存取權。 | 本身不是完整身分驗證協定。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 容器式 CI job 與 webhook。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Drone Server 接收 webhook 並排程，Runner 執行 pipeline。版本、授權及 Git provider 整合需核對。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Git provider webhook"]
  N1["Drone Server"]
  N2["Runner"]
  N3["Steps"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依 Drone 官方 server/runner 文件配置 OAuth app、RPC secret、server host/proto、TLS；使用獨立 Lab repo。

**完整可複製練習配置：** [開啟 Lab](../19-labs/ci-iac.md)。

### 操作指令／查詢範例

```bash
docker compose ps
docker compose logs --tail 50
# .drone.yml 示例見下方 CI Lab
```

## 4. 怎麼知道成功？

確認 webhook 到達、repo activated、runner online；測試 pipeline status。

## 5. Kubernetes／容器部署方法

使用支援的 Kubernetes runner 或維護部署方式，限定 namespace/service account；避免高權限 docker socket。

## 6. 維護、調校與排障

secret 管理、trusted repository、runner capacity、cache 與並行度；不允許任意未授權 privileged pipeline。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.drone.io/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
