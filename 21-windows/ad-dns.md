# Active Directory、DNS、GPO 與企業身分

> **學習目標：** AD DS 提供網域目錄、認證及群組管理，與 Entra ID 雲端身分服務不同。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

AD 依賴 DNS 和時間同步。OU/GPO 提供治理邊界，不能將 OU 等同安全隔離。多人使用時採個人帳號與群組授權。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["DNS SRV"]
  N2["Domain Controller"]
  N3["Kerberos / LDAP"]
  N4["GPO"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

建立獨立 Lab 網段與兩台 VM（測試 DC/成員主機），依 Microsoft 官方 AD DS 部署步驟建立新測試 forest；不與公司網域互通。

### 操作範例

```powershell
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.lab.example.com
# 以下需安裝 AD 管理模組及獲准權限
Get-ADDomain
Get-ADDomainController -Filter *
repadmin /replsummary
gpresult /r
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

查詢網域名稱需換成 Lab 的實際名稱。repadmin 檢查複寫，不代表所有認證成功；核對 DNS、NTP、SYSVOL、Kerberos 與權限。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

驗證成員加入測試網域、GPO 套用、AD 備份與隔離還原演練。不得把真實帳號或網域資訊放在公開文件。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
