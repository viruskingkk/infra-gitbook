# 故障演練：網站 502 / 503 / 504

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| 502 / 503 / 504 | HTTP status codes | 502 為無效上游回應，503 為服務暫不可用，504 為閘道等待上游逾時。 | 先找出回傳錯誤的元件，不能僅憑狀態碼判定根因。 |
| LB | Load Balancer | 負載平衡器；分配流量至後端。 | 查看 target health。 |
| Upstream | Upstream | 代理轉送請求的上游服務。 | 查網路、應用、DB 等依賴。 |
| DB | Database | 資料庫；持久管理與查詢資料的系統或資料集合。 | 訂單資料庫。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 先判斷錯誤由哪一層產生，再用證據縮小範圍。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

502 常見 upstream 無效回應或連線故障；503 常見服務不可用；504 常見 gateway 等待上游逾時。實際定義與產品日誌為準。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Client"]
  N1["CDN / LB"]
  N2["Nginx"]
  N3["App"]
  N4["DB / MQ"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

使用隔離 Nginx Lab，停止測試 backend，觀察 proxy status；重啟後驗證。不得在正式站模擬中斷。

### 操作範例

```bash
docker compose ps
docker compose logs --tail 50 proxy
curl -I --max-time 5 http://127.0.0.1:8080
# 只限 Lab：docker compose stop web
# 測試後：docker compose start web
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

若 LB target healthy 但業務失敗，檢查 health path 是否過於簡單；不能用放大 timeout 掩蓋 DB/queue bottleneck。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

提交故障時及復原後 HTTP status、log、時間與根因假設；驗證業務正常。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://nginx.org/en/docs/http/ngx_http_proxy_module.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
