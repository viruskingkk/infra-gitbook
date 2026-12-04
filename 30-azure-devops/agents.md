# Self-hosted Agents：Windows、Linux、Pool、離線準備及異常排查

> 公開教學與隔離 Lab。實際版本、授權、網路、憑證與正式環境權限須先確認；下列並非特定客戶實際部署紀錄。

## 1. 名詞解說
Capability 是 Agent 可提供的工具或屬性；Demand 是 Job 要求；PAT（Personal Access Token）是個人存取權杖；Listener token / job token 依 Agent 流程用於接收與執行工作；Parallel job 是同時執行的工作授權／容量限制，不等於 Agent 台數。

## 2. 架構與安全
```mermaid
flowchart LR
 A["ADO Services or Server"] --> B["Build pool"]
 A --> D["Restricted deploy pool"]
 B --> F["Internal feed"]
 D --> T["Authorized IIS / Linux"]
 B -.-> L["Agent diagnostics / monitoring"]
 D -.-> L
```

Agent 主動連線到平台並取得 job（具體網路依服務）。部署區不必接受任意 Internet 入站，但 ADO Services 必須有核准外部連通。使用分離 VM、最小權限服務帳號、工作目錄、網路與 pool permissions。不要讓 PR 及正式部署共用 Agent、長期憑證或 Docker socket。Agent 執行任意核准的 job code，安全邊界應以信任等級設計。

## 3. 安裝步驟
Project/Organization Settings → Agent pools → Add pool → New agent，選 OS/architecture，下載與 ADO 版本相容的官方套件及依賴。離線環境經核准匯入並驗證來源/hash，將 CA 加入信任、確認 DNS/TLS/Proxy 及平台 URL。在隔離 Linux 主機以專用非 root 帳號解壓至新目錄：
```bash
# 在已解壓的官方 Agent 目錄，以核准服務使用者執行
./config.sh
# 互動輸入平台 URL、pool、Agent name、核准註冊身份
sudo ./svc.sh install
sudo ./svc.sh start
sudo ./svc.sh status
# 檢查 _diag 內相應時間的日誌，不對外公開
```

Windows 在獨立 VM 解壓官方 Agent package，執行 config.cmd，依官方步驟註冊為 service，指定受控服務身份；依產品版本需要適當本機管理權限。
```powershell
# 先確認已位於核准的 Agent 目錄
.\config.cmd
Get-Service | Where-Object Name -like 'vstsagent*'
Get-ChildItem .\_diag | Sort-Object LastWriteTime -Descending | Select-Object -First 5 Name,LastWriteTime
dotnet --info
java -version
node --version
```

註冊所需 token/身份與實際 job 權限分離；勿在公開腳本保存 token。安裝工具後依官方流程重新啟動 Agent 讓 capabilities 更新。不同語言 pool 不必預裝所有工具。以唯讀測試 job 驗證 service user 的 PATH、CA、SDK、temp/work 及 feed（避免印出環境全部變數）。

## 4. 排障
| 症狀 | 順序 |
|---|---|
| Agent Offline | service、TLS、DNS、proxy、平台、診斷 log |
| Job queued | pool permissions、online agents、parallel jobs、capability/demand |
| 手動 build 正常，Agent 失敗 | 執行身份、工作目錄、PATH、工具版本、權限 |
| checkout 失敗 | Repo permission、token scope、CA、Git/代理 |
| Disk full | workspace、cache、artifact、日誌保留；不刪正在執行的工作 |

正式更新前 drain/停用接新 job、等既有 job 完成，驗證版本相容，分批更新。不得停用 TLS 驗證當修復。官方：[Agent 概念及安裝入口](https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/agents)、[Windows agents](https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/windows-agent)、[Linux agents](https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/linux-agent)。未實際註冊 Agent。
