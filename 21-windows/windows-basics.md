# Windows Server：角色、服務、事件及更新

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Event Log | Windows Event Log | Windows 事件紀錄系統。 | 查看 System、Application、Security。 |
| Windows Service | Windows service | 由服務控制管理員管理的背景程式。 | Get-Service 查詢運行狀態。 |
| NTFS | New Technology File System | Windows 常見檔案系統，支援 ACL 等功能。 | 管理檔案權限。 |
| ACL | Access Control List | 存取控制清單。 | 控制使用者或群組對檔案的權限。 |
| NTP | Network Time Protocol | 網路時間協定。 | 維持主機時間一致，避免認證與日誌問題。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Windows Server 維運以角色、服務、事件、資源、帳號與更新為核心。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

Windows Service 類似長期運行的 daemon；Event Viewer 依 System/Application/Security 等 log 分類。Windows Update 與重啟需安排維護窗口。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Windows host"]
  N1["Service / Role"]
  N2["Event Log"]
  N3["Monitoring / Backup"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

使用合法授權的隔離 Windows Server VM，設定管理帳號、Windows Firewall、DNS、NTP，建立快照但另做可還原備份。下列在 PowerShell 執行。

### 操作範例

```powershell
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion
Get-Service | Where-Object Status -eq 'Stopped'
Get-WinEvent -FilterHashtable @{LogName='System'; Level=2; StartTime=(Get-Date).AddHours(-1)} -MaxEvents 20
Get-Volume
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

停止服務不一定異常；依服務 startup type、相依性及角色判斷。事件 ID 要搭配 provider 與時間。更新先測試再分批。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認事件、磁碟、必要服務、遠端管理通道及更新狀態；復原後以業務功能驗證。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://learn.microsoft.com/en-us/windows-server/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
