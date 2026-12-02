# 演練：版本發布、Smoke Test、回滾與資料相容性

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Smoke Test | Smoke Test | 冒煙測試；快速確認部署後核心功能可用。 | HTTP 200 加上關鍵交易驗證。 |
| Artifact | Artifact | 工作產出；可保存的建置或測試結果。 | image、報告或二進位檔案。 |
| Canary | Canary release | 金絲雀發布；先讓小部分工作負載或流量使用新版本。 | 驗證正常才擴大。 |
| Rollback | Rollback | 回滾；將版本或配置回到已知可用狀態。 | 應用回滾不等於資料庫回復。 |
| CI/CD | Continuous Integration / Continuous Delivery or Deployment | 持續整合及交付／部署的工程流程。 | 測試、建置、核准、發布、驗證。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| Commit | Commit | 版本控制中的變更快照紀錄。 | 可追蹤某次配置更新。 |
| GitOps | GitOps | 以版本控制保存期望狀態，透過控制器等方式持續調和。 | Argo CD 監看 Git 與 Kubernetes 差異。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 版本可回滾不代表資料可回滾；先定義 artifact、環境和驗證。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Build once/promote same digest；正式部署用受控身份及核准。schema 採相容的 expand/contract 時較能降低回滾風險。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Git commit"]
  N1["Artifact"]
  N2["Stage"]
  N3["UAT"]
  N4["Approval"]
  N5["Prod"]
  N6["Verify / Stop"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
  N4 --> N5
  N5 --> N6
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在隔離 K8s 使用既有 demo-web Deployment，先記錄 image 與 rollout history，經核准測試變更後再驗證。

### 操作範例

```bash
kubectl -n handbook-lab get deploy demo-web -o jsonpath='{.spec.template.spec.containers[*].image}'
kubectl -n handbook-lab rollout history deployment/demo-web
kubectl -n handbook-lab rollout status deployment/demo-web --timeout=120s
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

測試失敗先停止下一批，再確認 previous revision、資料相容性與回滾條件；GitOps 必須同步 revert Git。正式回滾不能只依 Pod Ready。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

提交 commit/artifact、部署證據、測試結果、回滾前後版本與業務驗收。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
