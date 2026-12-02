# Python：API、JSON、Timeout 與維運工具

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Python | Python | 通用程式語言；常用於自動化與資料處理。 | 呼叫 API 並解析回應。 |
| Exception | Exception | 執行時例外。 | try/except 處理錯誤。 |
| Timeout | Timeout | 操作等待超過預設時間的限制。 | HTTP 請求設 timeout。 |
| venv | Virtual environment | Python 隔離套件安裝環境。 | 避免不同專案依賴互相干擾。 |
| API | Application Programming Interface | 應用程式介面；定義系統間的呼叫方式。 | CLI 或自動化呼叫雲端 API。 |
| JSON | JavaScript Object Notation | 常用結構化資料交換格式。 | API response。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Python 適合跨平台自動化、API 查詢、資料轉換及報告。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

呼叫 API 必須設定 timeout、處理 HTTP/JSON 失敗，重試需有上限且只在安全情境；不把 token 寫死。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["HTTP / Local input"]
  N1["Validate"]
  N2["Parse"]
  N3["Report"]
  N4["Exit code"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

安裝 Python 3，建立隔離 venv。以下只以本機測試 HTTP endpoint 為例，先啟動 python -m http.server 8000 --bind 127.0.0.1。

### 操作範例

```python
import json
from urllib.request import urlopen
from urllib.error import URLError

url = "http://127.0.0.1:8000/"
try:
    with urlopen(url, timeout=5) as response:
        print(json.dumps({"status": response.status}))
        if response.status != 200:
            raise SystemExit(1)
except (URLError, TimeoutError) as exc:
    print(json.dumps({"error": type(exc).__name__}))
    raise SystemExit(1)
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

對外部 API 使用 TLS、授權、分頁、rate limit 與安全的 secret 注入；記錄 request ID，不輸出完整 response 中的個資。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

python -m py_compile health.py；測試本機 endpoint 正常及停止時 exit code；不可將錯誤吞掉當成功。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.python.org/3/library/urllib.request.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

可複製原始檔：[GitHub 範例程式](https://github.com/viruskingkk/infra-gitbook/blob/main/22-scripting/examples/http-health.py)。
