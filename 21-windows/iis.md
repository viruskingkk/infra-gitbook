# IIS：網站、Application Pool、TLS 與排障

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Application Pool | Application pool | IIS 應用程式集區；隔離與管理網站工作程序。 | 單一集區可有自己的身分及回收設定。 |
| Binding | IIS site binding | 網站的協定、IP、port 與主機名稱綁定。 | HTTPS 另需相符憑證。 |
| HTTP | Hypertext Transfer Protocol | Web 請求與回應協定。 | 檢查 HTTP 狀態碼與 IIS log。 |
| IIS | Internet Information Services | Microsoft Web 伺服器。 | 網站 binding 與 application pool。 |
| Role | Role | 依語境為 Ansible 任務組織單位或權限角色。 | Ansible role 重用配置，IAM role 控制存取。 |
| Queue | Queue | 佇列；待處理訊息的集合，具體語意依產品。 | 工作派送。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** IIS 將 HTTP request 路由到站點與應用程式集區。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Binding 由 IP/port/hostname 等決定；Application Pool 提供執行程序與身份隔離。HTTP 503 可能是 app pool stopped、queue 或應用故障。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["IIS binding"]
  N2["App Pool"]
  N3["Application"]
  N4["DB"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

於隔離 Windows Server VM 使用 Server Manager 新增 Web Server (IIS) role；建立 Lab site、獨立 pool 及測試頁，綁定私人位址。安裝 Web-Scripting-Tools 後可使用 WebAdministration 模組。

### 操作範例

```powershell
Import-Module WebAdministration
Get-Website
Get-ChildItem IIS:\AppPools
Get-WebBinding
Test-NetConnection -ComputerName localhost -Port 80
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

先檢查 binding、DNS/TLS、pool identity、filesystem ACL、event log、IIS access log 與應用依賴。不要把完整 stack trace 顯示給公網。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認 HTTP status、應用功能、服務帳號權限、TLS certificate、回滾方式及日誌保存。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://learn.microsoft.com/en-us/iis/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
