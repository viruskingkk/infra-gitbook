# FinOps：多雲成本、標籤、容量與預算

## 閱讀前：專業名詞與縮寫解說

英文原名、中文解釋及使用情境如下；指令與參數保留原文。

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| FinOps | Cloud Financial Operations | 雲端財務營運方法；結合工程、財務與業務管理成本。 | 按 owner 分攤並比較單位成本。 |
| Egress | Egress | 出站流量；資料離開網路、區域或服務。 | 跨雲複寫可能增加傳輸費。 |
| LB | Load Balancer | 負載平衡器；將流量分配至後端。 | LB 本身也需要高可用。 |
| DR | Disaster Recovery | 災難復原；重大故障後恢復資料與服務的計畫。 | 異地還原與業務驗證。 |
| SLA | Service Level Agreement | 服務水準協議；與客戶約定的承諾及條件。 | 違約可能有補償，依合約。 |
| Snapshot | Snapshot | 快照；保存某時間點的資料或資源狀態。 | 與來源同故障域的快照不一定是獨立備份。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 成本優化不是單純砍資源；要以同樣的業務與可靠性目標衡量單位成本。

**適用範圍：** 公開通用技術教學；進階拓撲與配置為參考設計，不是特定企業正式環境紀錄。所有命令先在獲准的隔離 Lab 驗證。

## 1. 觀念與元件

成本類別包括 compute、storage、network egress、LB、logging、license、support。預算告警不等於硬性支出上限。

## 2. 架構與資料流

```mermaid
flowchart LR
  N0["Billing"]
  N1["Allocation"]
  N2["Baseline"]
  N3["Optimization"]
  N4["Verify"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
```

箭頭表示概念上的依賴或資料流，實際拓撲依版本與部署模式調整。

## 3. 安裝／準備與實作

先匯出帳單，按 service/env/owner 分組，記錄尖峰與正常用量；建立閒置、未使用 IP、volume、snapshot、log retention 的待審清單。

### 操作範例

```bash
# 假設月成本 1200、每月成功交易 600000
python3 -c 'print(1200/600000)'
```

注意：命令中的 Lab 名稱、路徑、區域與連線目標須換成自己的測試環境；工具及權限需先準備。未標明為可執行的註解／概念片段不是完整部署腳本。

## 4. 日常維護、效能調校與排障

先找無風險浪費，再做 rightsizing、autoscaling、購買承諾折扣；任何縮減備援前要確認故障後容量。

先確認基準、近期變更及實際證據，才決定調整項目。正式變更須有核准、備份、影響範圍、停止條件與回復方案。

## 5. 驗收與練習

同一流量與 SLA 下比較成本、延遲、錯誤率；一次性遷移成本、維護工時及承諾期間要列入。

- 記錄實際輸出、開始／結束時間及未通過項目。
- 能解釋何時不能直接套用本範例。
- 未完成實機驗收，不宣稱 Production Ready。

## 6. 參考及延伸

- [官方產品／技術文件](https://www.finops.org/framework/)
- [Linux 故障排查](../01-foundations/linux-diagnostics.md)
- [事件應變](../04-reliability/incident-response.md)
- [備份與 DR](../04-reliability/backup-dr.md)
