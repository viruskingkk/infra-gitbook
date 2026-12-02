# Linux、Docker、Kubernetes 安全基線

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Pod | Pod | Kubernetes 最小調度單位，可含一個或多個容器。 | 同 Pod 容器共享網路 namespace。 |
| limits | Resource limits | 資源上限；CPU 與記憶體限制效果不同。 | CPU 可能 throttling、記憶體可能 OOM。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 修補、最小暴露與 workload 隔離。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

安全基線包含資產、版本、身份、網路、服務、稽核與備份，不只是一次弱點掃描。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Asset inventory"]
  N1["Baseline"]
  N2["Scan"]
  N3["Remediate"]
  N4["Verify"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

先盤點 Lab，使用唯讀檢查確認 listening ports、updates、帳號及容器權限；正式修補需核准、canary、備份。

### 操作指令／查詢範例

```bash
ss -lnt
systemctl --failed
docker ps
kubectl -n handbook-lab get pods
```

## 4. 怎麼知道成功？

建立基準清冊及例外 owner；不掃描未授權網路。

## 5. Kubernetes／容器部署方法

設定 Pod Security Standards、non-root、capability drop、readOnlyRootFilesystem（相容時）、seccomp、resource limits、image provenance。

## 6. 維護、調校與排障

關閉不需要的服務、限制 SSH、更新套件、集中日誌；監控配置漂移及 patch compliance。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/concepts/security/pod-security-standards/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
