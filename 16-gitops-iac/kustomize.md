# Kustomize：Base、Overlay 與 Patch

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Overlay | Kustomize overlay | 覆蓋層；在共用 base 上套用環境差異。 | overlays/prod。 |
| Repo | Repository | 儲存庫；保存版本化檔案與歷史。 | GitHub repo。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |
| GitOps | GitOps | 以版本控制保存期望狀態，透過控制器等方式持續調和。 | Argo CD 監看 Git 與 Kubernetes 差異。 |
| YAML | YAML Ain't Markup Language | 常用人類可讀配置格式。 | Kubernetes manifest 與 pipeline。 |
| Stage | Staging | 預備或整合驗證環境；定義依組織。 | 驗證 artifact 與設定。 |
| Deployment | Deployment | 管理無狀態應用副本及滾動更新的 Kubernetes 資源。 | 兩個 Web Pod。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 不使用模板的 Kubernetes 配置組合。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Kustomize 以 base、overlay、patch 產生環境差異，kubectl 已整合支援。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Base resources"]
  N1["Overlay patches"]
  N2["Rendered manifests"]
  N0 --> N1
  N1 --> N2
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

建立 base Deployment/Service，overlay 修改 namespace、replicas 或 image；下方以 repo 內 overlays/stage 路徑為例。

### 操作指令／查詢範例

```bash
kubectl kustomize overlays/stage
kubectl diff -k overlays/stage
# 經核准且確認 context 後才 kubectl apply -k overlays/stage
```

## 4. 怎麼知道成功？

確認渲染 image、namespace、labels 與 selector，diff 無未預期資源。

## 5. Kubernetes／容器部署方法

與 GitOps Application path 結合；避免把原始明文 secret 放入 generator 或 repo。

## 6. 維護、調校與排障

小型 overlay 避免複製全部 YAML；針對 patch 目標、版本相容性與生成 name hash 寫檢查。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
