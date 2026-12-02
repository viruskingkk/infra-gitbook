# Linux 主機故障排查：從症狀到證據

## 我的維運方法

先確認故障範圍，區分應用異常與主機異常，再觀察近期變更。不要一看到 CPU 高就重啟程序，也不要因為 free memory 低就判定記憶體不足。Linux 會利用閒置記憶體做快取，應檢查 available、swap activity 及 OOM 證據。

## 第一輪唯讀檢查

```bash
uptime
free -h
vmstat 1 5
df -hT
df -i
ss -s
systemctl --failed
journalctl -p err --since '30 minutes ago' --no-pager
```

| 症狀 | 優先指標 | 進一步檢查 |
|---|---|---|
| Load 高 | runnable、blocked、CPU iowait | top、pidstat、iostat -xz 1 5 |
| 磁碟異常 | 容量、inode、latency | df、du、iostat、kernel log |
| 服務連不上 | socket、listen、route | ss -lntp、ip route、curl |
| 記憶體壓力 | available、swap、OOM | free、vmstat、journalctl -k |

工具可能需要先安裝 sysstat 或具備適當權限。高 I/O 與高 load 不必然代表同一原因，需交叉比對。

## Runbook 驗收

- 記錄受影響服務、時間與部署版本。
- 保留處置前的指標及日誌；有授權才進行變更。
- 復原後確認業務探測成功，而不只是 process running。
- 將可重複的唯讀檢查加入自動化模板。

延伸：[事故應變](../04-reliability/incident-response.md)。
