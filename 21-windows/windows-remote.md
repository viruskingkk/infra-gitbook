# Windows 遠端管理：RDP、WinRM、WorkSpaces 與備份

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| WSMan | Web Services for Management | Web Services 管理通訊規格；WinRM 使用的協定之一。 | PowerShell Remoting 可透過 WSMan 執行。 |
| Firewall | Firewall | 防火牆；依規則控制網路流量。 | 僅允許管理網段連線。 |
| RDP | Remote Desktop Protocol | 遠端桌面協定。 | 透過受控私網管理 Windows。 |
| WinRM | Windows Remote Management | Windows 遠端管理服務。 | PowerShell Remoting 常用 WSMan/WinRM。 |
| MFA | Multi-Factor Authentication | 多因素驗證。 | 密碼加安全金鑰或其他獨立因素。 |
| Kerberos | Kerberos | 使用票證的網路認證協定。 | AD 網域認證需正確 DNS/時間。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 遠端管理的主要目標是可控、可稽核及可復原，不是將 RDP/WinRM 直接公開。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

RDP 提供桌面管理，PowerShell Remoting 通常使用 WSMan/WinRM（或支援的 SSH）。AWS WorkSpaces 是託管虛擬桌面，與自行運維 EC2 Windows 不同。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Admin"]
  N1["VPN / Bastion / Managed access"]
  N2["RDP / WinRM"]
  N3["Windows host"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在隔離 Lab 設定私有網路、最小權限帳號及受信任管理端；依官方指引啟用 Kerberos/HTTPS 等適用安全方式。不要為便利啟用 Basic + 未加密傳輸。

### 操作範例

```powershell
Get-Service WinRM
Get-NetFirewallProfile
Test-NetConnection -ComputerName localhost -Port 5985
Get-ScheduledTask | Select-Object -First 10 TaskName,State
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

確認服務、listener、路由、firewall、身份及帳號授權。WorkSpaces 另查 directory、client health、連線與使用者狀態。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

以授權使用者驗證遠端連線及拒絕未授權帳號；備份後在隔離 VM 還原，不能以 snapshot 成功等同 DR。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://learn.microsoft.com/en-us/powershell/scripting/security/remoting/winrm-security)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
