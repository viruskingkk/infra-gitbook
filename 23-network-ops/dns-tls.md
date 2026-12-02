# DNS、TLS、憑證鏈與 Web 速度排查

> **學習目標：** 網頁故障可能出現在 DNS、TCP、TLS、HTTP、上游依賴或客戶端。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

DNS TTL 影響快取，不保證立即切換。TLS 需驗證 hostname、鏈、有效期間及協定。TTFB 包含多階段時間。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["DNS resolver"]
  N1["TCP"]
  N2["TLS"]
  N3["HTTP"]
  N4["Backend"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

安裝 curl、openssl、dig（或使用系統 DNS 工具）。以 example.com 作公開正常探測，不涉及負載測試。

### 操作範例

```bash
dig example.com A
curl -sS -o /dev/null -w 'dns=%{time_namelookup} tcp=%{time_connect} tls=%{time_appconnect} first=%{time_starttransfer} total=%{time_total}\n' https://example.com/
openssl s_client -connect example.com:443 -servername example.com -verify_hostname example.com -verify_return_error </dev/null
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

curl 時間為累計值，差值需按連線是否重用、proxy、TLS 情境解讀。不要使用 -k 跳過憑證驗證當修復方案。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

比對正常基準與故障時間、TLS 驗證及 HTTP 狀態；定期監控憑證有效期。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://curl.se/docs/manpage.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
