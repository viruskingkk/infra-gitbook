# OPS HUB：自助式維運平台的設計原則

## 為什麼需要操作入口？

過去我曾建立 OPS HUB、ConfigMap Viewer、Project Onboarding、DB Backup、Production Outcome Checker 等工具。這些工具與 GitOps、標準化流程共同降低了正式環境直接 SSH／CLI 操作需求（過往案例超過 80%）。效益來自整體流程，不應歸功於單一畫面。

| 功能 | 使用者價值 | 控制要求 |
|---|---|---|
| 服務查詢 | 快速查看狀態及版本 | 唯讀、敏感欄位遮罩 |
| 變更申請 | 統一參數與核准 | 權限、驗證、審批 |
| 例行維運 | 降低重複操作 | 任務白名單、分批 |
| 結果查詢 | 明確是否成功 | Job ID、證據、審計 |

```mermaid
graph LR
  U[Engineer] --> P[Portal / SSO]
  P --> R[Policy / Approval]
  R --> A[AWX / CI API]
  A --> E[Execution / Audit]
```

## 工程原則

- 先利用現成工具的 UI 與 API，再補上真實缺口。
- 後端授權不能只靠前端隱藏按鈕；每次請求都驗證角色與目標。
- 不允許未審查的任意指令、密碼或高權限 token 出現在 UI 或日誌。
- 以任務狀態區分 queued、running、failed、verified，而非單一綠色成功訊息。

驗收：以低權限使用者測試越權拒絕、核准、重複請求、超時及失敗；確認完整稽核鏈。
