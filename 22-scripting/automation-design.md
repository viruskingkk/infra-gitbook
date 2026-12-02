# 維運自動化設計：安全批次、冪等、重試與 Audit

> **學習目標：** 可靠的自動化必須有清冊、權限、驗證及停止條件，不能只把人工指令放到迴圈裡。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

冪等表示重複執行不引入多餘變更；retry 只適合可重試的操作。未確認交易狀態時重送可能造成重複。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Inventory"]
  N1["Pre-check"]
  N2["Canary"]
  N3["Batch"]
  N4["Post-check"]
  N5["Audit"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
  N4 --> N5
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

設計一個 20 台虛構主機、每批 5 台的唯讀模擬。第一批失敗時不再執行下一批。

### 操作範例

```python
hosts = list(range(1, 21))
for i in range(0, len(hosts), 5):
    batch = hosts[i:i+5]
    print("precheck", batch)
    ok = 3 not in batch  # 合成故障
    if not ok:
        print("STOP; remaining hosts not verified")
        break
    print("verified", batch)
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

正式版需要 per-host timeout、結果分類、job ID、RBAC、核准、併發限制與回復計畫；AWX/Ansible 以 serial 及 any_errors_fatal 等機制實作。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

驗證 first-batch failure、unreachable、partial success 與重跑；未執行不能算成功。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://docs.ansible.com/ansible/latest/playbook_guide/playbooks_strategies.html)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)

可複製原始檔：[GitHub 範例程式](https://github.com/viruskingkk/infra-gitbook/blob/main/22-scripting/examples/batch-simulator.py)。
