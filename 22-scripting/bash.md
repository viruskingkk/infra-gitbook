# Bash：變數、條件、迴圈、錯誤與安全執行

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Shell | Shell | 解讀命令並啟動程序的介面。 | Bash 是常見 Shell。 |
| Bash | Bourne Again Shell | 支援腳本與互動操作的 Shell。 | 透過變數、迴圈、條件組合維運流程。 |
| Exit Code | Process exit code | 程序結束時的整數狀態。 | 用 $? 取得上一命令狀態。 |
| Pipe | Pipeline / pipe | 將一個程序的標準輸出接至下一個程序的標準輸入。 | grep、awk 等文字處理。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Shell script 將操作變成可重複執行的流程，應明確處理失敗與輸入。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

使用雙引號保護變數、避免 eval、區分 stdout/stderr；set -e 有語境例外，不可代替所有錯誤檢查。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Input"]
  N1["Validate"]
  N2["Execute"]
  N3["Exit status"]
  N4["Log"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

在 Linux Lab 建立 health.sh，使用下方唯讀 script；以 bash -n 檢查語法，安裝 shellcheck 可做靜態檢查。

### 操作範例

```bash
#!/usr/bin/env bash
set -euo pipefail
printf '=== HEALTH ===\n'
uptime
df -hP
if ! command -v systemctl >/dev/null; then
  printf 'systemctl unavailable; skip\n' >&2
else
  systemctl --failed --no-pager
fi
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

以非 root 執行、記錄 exit code；避免在 log 輸出 secret。對 sudo、delete、restart 加明確核准與環境檢查。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

bash -n health.sh；有 ShellCheck 時執行 shellcheck health.sh；測試命令失敗是否有清楚結果。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.gnu.org/software/bash/manual/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

可複製原始檔：[GitHub 範例程式](https://github.com/viruskingkk/infra-gitbook/blob/main/22-scripting/examples/health.sh)。
