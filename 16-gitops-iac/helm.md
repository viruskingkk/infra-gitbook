# Helm：Chart、Values、Release 與 Rollback

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Values | Helm values | Helm chart 的參數輸入。 | 各環境 replicas 或 resource 不同。 |
| CRD | Custom Resource Definition | 自訂資源定義；擴充 Kubernetes API 類型。 | Operator 用 CRD 管理資料庫。 |
| CLI | Command-Line Interface | 命令列介面。 | kubectl、aws cli。 |
| Least privilege | Least privilege | 最小權限原則；只授予完成任務所需權限。 | 限制部署身份只能寫入指定環境。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| PVC | PersistentVolumeClaim | 持久卷申請；工作負載提出的儲存需求。 | 由 StorageClass 或既有 PV 提供。 |
| Rollout | Rollout | 部署更新逐步推進的過程。 | kubectl rollout status 檢查進度。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Kubernetes 套件管理與參數化。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Chart 包含 templates、metadata、values；release 為叢集中的實例。values 是覆蓋設定，不能忽略 schema/版本。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Chart + Values"]
  N1["Render"]
  N2["Kubernetes Release"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方安裝 Helm CLI，下載可信 chart 固定版本並審查 values、CRD 及 image。下方以本機 chart ./demo-chart 為例。

### 操作指令／查詢範例

```bash
helm create demo-chart
helm lint ./demo-chart
helm template demo ./demo-chart -n handbook-lab
helm upgrade --install demo ./demo-chart -n handbook-lab --create-namespace --dry-run
```

## 4. 怎麼知道成功？

render 結果與期望資源相符；dry-run 不等同應用健康。正式 apply 後檢查 rollout。

## 5. Kubernetes／容器部署方法

Helm 渲染 K8s 資源；設定 environment values、secret 外部來源、namespace 與 least privilege。

## 6. 維護、調校與排障

helm history/rollback 可回復 release manifests，但不能回復 DB schema 或 PVC 資料；CRD 生命週期另行管理。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://helm.sh/docs/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
