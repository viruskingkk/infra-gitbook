# Production Incident 與 AI 輔助排障

## 事故處理流程

過去曾透過 AI 輔助日誌分析，在一個原本需數小時定位與修復的事故情境中，將修復時間縮短至一小時內。這是個案成果，不等於正式統計的 MTTR。

```mermaid
graph LR
  A[Alert] --> B[Impact / Severity]
  B --> C[Evidence / Mitigation]
  C --> D[Recovery / Verification]
  D --> E[RCA / Follow-up]
```

## 第一輪通報模板

| 欄位 | 內容 |
|---|---|
| Impact | 受影響服務、客戶及業務功能 |
| Status | 已知、未知、是否持續惡化 |
| Action | 已執行與預計執行的授權操作 |
| Owner | 事故指揮及各技術責任人 |
| Next update | 下一次更新時間 |

優先採用可逆措施止血，避免未保存證據就大範圍重啟。若涉及個資、憑證或未知資料異動，先隔離風險並通知權責人。

## AI 使用原則

僅提供已去識別化的必要資料給獲准的 AI 工具；移除 token、密碼、客戶識別碼與內部敏感內容。AI 的根因假設必須以指標、變更紀錄或測試結果證實，不能自動執行高風險修復。

RCA 不以追究個人為目的。改善項目需具備責任人、期限、驗收方式，並將有效步驟寫回 Runbook。
