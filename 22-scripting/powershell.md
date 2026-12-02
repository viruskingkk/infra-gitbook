# PowerShell：物件 Pipeline、錯誤控制與主機清冊

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| PowerShell | PowerShell | 以物件為核心的命令列及腳本環境。 | 管理 Windows 及跨平台系統。 |
| Cmdlet | Command-let | PowerShell 的指令單位。 | Get-Service。 |
| Pipeline | Object pipeline | PowerShell 將物件傳給下一個命令。 | Where-Object、Select-Object。 |
| Exception | Exception | 執行時的例外狀況。 | try/catch 處理終止錯誤。 |
| Inventory | Ansible inventory | 清冊；定義受管主機與分組。 | 按環境及故障域分批。 |
| JSON | JavaScript Object Notation | 常用結構化資料交換格式。 | API response。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** PowerShell 在 pipeline 傳遞物件而非純文字，適合 Windows 系統管理。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

$ErrorActionPreference='Stop' 影響部分 PowerShell 錯誤；外部程式的 exit code 仍需檢查 $LASTEXITCODE。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Cmdlet"]
  N1["Object pipeline"]
  N2["Filter / Select"]
  N3["JSON / CSV"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在 Windows Lab 的 PowerShell 中儲存 inventory.ps1，使用不修改主機的唯讀清冊；不要求放寬 execution policy 或停用防護。

### 操作範例

```powershell
$ErrorActionPreference = 'Stop'
$os = Get-CimInstance Win32_OperatingSystem
[pscustomobject]@{
    Computer = $env:COMPUTERNAME
    OS = $os.Caption
    LastBoot = $os.LastBootUpTime
    FreeMemoryMiB = [math]::Round($os.FreePhysicalMemory / 1024, 1)
} | ConvertTo-Json
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

使用 -WhatIf（適用 cmdlet）預覽變更，try/catch 記錄錯誤；遠端執行使用已授權身份。不要上傳主機名等內部清冊。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

確認 JSON 可解析、欄位正確；實際執行前審閱所有修改型 cmdlet。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://learn.microsoft.com/en-us/powershell/scripting/overview)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

可複製原始檔：[GitHub 範例程式](https://github.com/viruskingkk/infra-gitbook/blob/main/22-scripting/examples/inventory.ps1)。
