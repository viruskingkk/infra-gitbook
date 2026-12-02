# IAM、RBAC、Secret 與憑證治理

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| RBAC | Role-Based Access Control | 角色型存取控制；將權限依角色分配。 | 只允許 CI 在特定 namespace 部署。 |
| Audit | Audit | 稽核；記錄並查核誰在何時做了什麼。 | 審核正式環境部署紀錄。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 最小權限、短效身份、輪替與稽核。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Authentication 驗證身份，authorization 決定可做什麼。長效 token、共享帳號及廣泛 cluster-admin 增加風險。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Identity"]
  N1["Authentication"]
  N2["Authorization"]
  N3["Audit"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

在 Lab 定義 read-only 與 deploy 角色，使用短效 token 或 workload identity；以測試帳號驗證允許及拒絕。

### 操作指令／查詢範例

```bash
kubectl auth can-i get pods -n handbook-lab
kubectl auth can-i create clusterrolebindings
aws sts get-caller-identity
```

## 4. 怎麼知道成功？

確認 context、identity、scope；不輸出 secret 值。AWS 命令僅在授權帳戶使用。

## 5. Kubernetes／容器部署方法

Secret base64 非加密；配置 encryption at rest、外部 secret manager、RBAC、network policy 及 rotation。

## 6. 維護、調校與排障

定期 access review、輪替、離職撤權、audit log；憑證外洩時先控風險、保全證據、輪替並調查使用紀錄。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/concepts/security/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
