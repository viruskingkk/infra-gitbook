# Windows IIS、Linux 與 Kubernetes 自動部署與回復設計

> 公開教學與隔離 Lab。實際版本、授權、網路、憑證與正式環境權限須先確認；下列並非特定客戶實際部署紀錄。

## 1. 名詞解說
IIS（Internet Information Services）是 Windows Web server；Application Pool 是應用程序隔離及身份執行單位；Hosting Bundle 是 ASP.NET Core IIS hosting 所需元件；systemd 是 Linux 服務管理系統；Smoke test 是部署後最小可用性檢查，不能取代完整業務測試。

## 2. Windows IIS 建置與維護
在獨立 Windows Server Lab，依 OS 角色及 framework 安裝 IIS、對應 .NET runtime/Hosting Bundle 或 ASP.NET Framework 功能。建立專用 site/app pool、實際 binding、測試憑證、受控 app identity 與寫入目錄 ACL。以核准 Windows Agent 產生 dotnet publish 或 MSBuild package；部署身份僅能修改目標 site 和必要服務。不是所有應用都使用同一 publish 方式。
```powershell
Import-Module WebAdministration
Get-Website
Get-ChildItem IIS:\AppPools
Get-WebBinding
Get-WinEvent -FilterHashtable @{LogName='Application';StartTime=(Get-Date).AddMinutes(-30)} -MaxEvents 30
# 已建立 Lab site 後，使用實際 binding 的核准 URL：
# Invoke-WebRequest -Uri http://localhost:8080/health -TimeoutSec 10
```

正式發布：備份 IIS config 與上一版已核准 artifact、確認變更窗口、停止或移出流量（依拓撲）、依核准 Web Deploy/版本化目錄切換、驗證 App Pool 和業務 health，再恢復流量。保留客戶 secrets 及環境配置，不直接用 rm -r 或 robocopy /MIR 覆蓋含資料目錄的站點；Web Deploy skip rules、ACL 與 backup 須先驗證。

## 3. Linux 版本化發布
```mermaid
flowchart LR
 A["Approved artifact"] --> H["Verify hash / signature"]
 H --> R["Release directory"]
 R --> C["Approved current pointer change"]
 C --> S["Service restart / reload"]
 S --> V{"Health and business OK?"}
 V -->|yes| E["Audit"]
 V -->|no| B["Stop and restore previous compatible version"]
```

以專用 app user、/opt/app/releases/<version> 與獨立 /etc/app 設定設計，systemd unit 指向核准版本入口。symlink 切換需在同一 filesystem 使用受控原子 rename；process 仍需 reload/restart。不得將 untrusted version 直接插入 shell 路徑或給 Agent 通用 sudo。下列是既有 Lab 的唯讀檢查：
```bash
systemctl status handbook-app --no-pager
journalctl -u handbook-app --since '15 minutes ago' --no-pager
ss -lnt
# curl --fail --max-time 5 http://127.0.0.1:8080/health
```

Java JAR、Node.js 等依 runtime、配置、log、dependency 驗證。可先用單機 Lab 再導入 LB drain/canary。

## 4. Kubernetes
以 image digest、namespace、RBAC、Deployment、Probe、Service、ConfigMap/Secret reference 交付；Helm/GitOps 若管理該資源，應透過核准宣告式變更而非人工覆寫。使用 [K8s Web Lab](../19-labs/kubernetes-web.md)。
```bash
kubectl config current-context
kubectl -n handbook-lab rollout status deploy/demo-web --timeout=120s
kubectl -n handbook-lab get pods,svc,endpointslices
kubectl -n handbook-lab rollout history deploy/demo-web
```

## 5. 失敗分類
IIS 500.30 查 ASP.NET Core runtime、startup、event log、identity；503 查 pool/queue；Linux exit code 查 runtime/config/permission；K8s Pending 查容量，CrashLoop 查 previous log；所有平台先保存證據，確認 data/schema 兼容再回復。官方：[IIS hosting](https://learn.microsoft.com/en-us/aspnet/core/host-and-deploy/iis/)、[Kubernetes Deployment](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)。未實機部署。
