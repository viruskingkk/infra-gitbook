# Linux 主機故障排查：從症狀到證據

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| CPU | Central Processing Unit | 中央處理器；執行程式指令。 | 高 CPU 需找出實際程序。 |
| I/O | Input / Output | 輸入輸出；例如磁碟讀寫及網路傳輸。 | 磁碟延遲可能拖慢 DB。 |
| OOM | Out of Memory | 記憶體不足；核心或容器限制可能導致程序被終止。 | 查 OOMKilled 與 kernel log。 |
| inode | Index node | 檔案系統記錄檔案中繼資料的結構。 | 大量小檔案可耗盡 inode，即使仍有磁碟容量。 |
| Kernel | Kernel | 作業系統核心；管理 CPU、記憶體、裝置及網路。 | sysctl 調整部分核心參數，需先驗證。 |
| systemd | systemd | Linux 服務與系統管理元件。 | systemctl 查服務、journalctl 查日誌。 |
| Runbook | Runbook | 操作手冊；記載症狀、步驟、驗收與回復方法。 | 值班人員依手冊處理告警。 |
| VM | Virtual Machine | 虛擬機；由虛擬化平台提供獨立作業系統環境。 | Proxmox 或 VMware 上的 Linux VM。 |
| Load average | Load average | Linux 一段時間內 runnable 與部分不可中斷等待工作量的平均。 | 高 load 不一定是 CPU 高。 |
| cgroup | Control group | Linux 核心管理程序群組資源的機制。 | 容器 CPU、記憶體限制。 |
| PSI | Pressure Stall Information | Linux 壓力停滯資訊；衡量工作因 CPU、記憶體或 I/O 資源而等待。 | 查看 /proc/pressure。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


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

## 實戰：一台 Linux 主機變慢，如何在 15 分鐘內縮小範圍

假設網站延遲由 100 ms 升至 2 秒。先記錄發生時間、受影響服務、最近發布及正常基準。以下命令為唯讀；sysstat、procps、iproute2 等工具依發行版安裝，使用授權測試機。

```mermaid
flowchart TD
 A["User latency"] --> B["Host and service baseline"]
 B --> C{"CPU runnable or blocked?"}
 C --> D["CPU / cgroup / process"]
 C --> E["Storage latency / blocked tasks"]
 B --> F["Memory / OOM"]
 B --> G["Network / dependency"]
 D --> H["Compare and verify"]
 E --> H
 F --> H
 G --> H
```

### 第一輪：主機、程序、資源

```bash
date -Is
uptime
nproc
free -h
vmstat 1 5
ps -eo pid,ppid,stat,%cpu,%mem,comm --sort=-%cpu | head -15
df -hT
df -i
ss -s
iostat -xz 1 5
pidstat -urd 1 5
```

| 指標 | 讀法 | 下一步 |
|---|---|---|
| Load average | 包含 runnable 與部分不可中斷等待任務，不是 CPU 百分比 | 比對 vCPU、vmstat r/b |
| vmstat r / b | runnable / blocked | r 持續高查 CPU；b 高查 I/O 等等待 |
| free available | 估計可供新程序使用的記憶體 | 查 si/so、OOM、cgroup |
| iostat await | I/O 平均完成時間（含排隊） | 與基準、裝置及 workload 比對 |
| df -i | inode 使用量 | 大量小檔案可耗盡 inode |
| ss | TCP 狀態、socket 資源 | SYN、TIME_WAIT、連線池與上游 |

容器 CPU quota 可能低於主機 vCPU，主機看似閒置仍可能 throttling。磁碟 %util 在多佇列 SSD 不等同飽和百分比；結合 latency、queue 及吞吐量。

### 第二輪：服務與日誌

```bash
systemctl status nginx --no-pager
journalctl -u nginx --since '30 minutes ago' --no-pager
journalctl -k --since '30 minutes ago' --no-pager
ss -lntp
curl -I --max-time 5 http://127.0.0.1/
```

若未安裝 Nginx，換成 Lab 實際服務。若 kernel log 出現 OOM 或 I/O error，保存證據；不要直接清 cache、kill 程序或執行修補。使用 lsof +L1 查找已刪除但仍開啟的檔案（需相應權限）；釋放空間須由服務 owner 核准，不隨意 truncate 活躍日誌。

### 可重現的新人練習

在獨立 VM 執行一個短時間 CPU 工作，另開終端觀察 pidstat：

```bash
timeout 15s sh -c 'while :; do :; done' &
pidstat -u 1 5
wait || true
```

只使用個人 Lab；預期一個 CPU core 被占用約 15 秒。觀察負載後恢復，不能推論正式網站必然因 CPU 高而變慢。提交「症狀 → 指標 → 根因假設 → 驗證 → 復原」五項證據。備份、修補與 systemd 變更需另行演練。

參考：[Linux kernel PSI](https://docs.kernel.org/accounting/psi.html) · [systemd journalctl](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html)。
