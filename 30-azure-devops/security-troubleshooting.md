# DevSecOps、Quality Gate、建置失敗排查與客戶技術輔導

> 公開教學與隔離 Lab。實際版本、授權、網路、憑證與正式環境權限須先確認；下列並非特定客戶實際部署紀錄。

## 1. 名詞
SAST（Static Application Security Testing）是靜態應用安全測試；SCA（Software Composition Analysis）盤點第三方依賴、漏洞及授權；SBOM（Software Bill of Materials）軟體物料清單；Quality Gate 是依政策判定是否允許流程繼續；CVE 是公開漏洞識別；CVSS 是漏洞嚴重度評分，不能單靠分數決定風險；False positive 是誤報。

## 2. 交付政策
```mermaid
flowchart LR
 P["PR review / SAST"] --> B["Build + test"]
 B --> C["SCA + SBOM"]
 C --> A["Artifact / image scan"]
 A --> G{"Policy passed or approved exception?"}
 G -->|yes| D["Environment approval + deployment"]
 G -->|no| X["Stop / remediation"]
 D --> V["Smoke / audit"]
```

依客戶授權選 SAST/SCA（如 SonarQube、核准 dependency scanner、Trivy 等），工具與 extension 版本、漏洞 DB、規則、license、離線更新需驗證。SAST 不等同 SCA；SonarQube 功能依版本/授權，不能假定基本 SAST 已包含完整 dependency vulnerability。掃描器出錯、報告缺失、DB 過期需明確 fail closed 或依正式核准例外，不將空報告當 PASS。環境核准人與 PR reviewer、部署身份依職責分離。

## 3. 排障矩陣
| Log | 階段 | 第一輪檢查 |
|---|---|---|
| NU1301 | NuGet restore | feed URL、DNS、CA、proxy、身份 |
| Could not resolve dependencies | Maven | mirror、plugin、parent POM、內網套件 |
| npm ERR 404 / ERESOLVE | npm | registry、scope、lockfile、peer dependency |
| No agent satisfies demands | Queue | pool、agent、parallel job、capabilities |
| MSBxxxx | Build | 讀實際錯誤編號、MSBuild/SDK/target framework |
| Quality Gate failed | Security | 報告、規則、掃描版本、例外 |
| 500.30 | IIS smoke | runtime、App Pool identity、event log |
| checksum mismatch | artifact | 停止部署，確認核准來源 |

先記 job/stage、commit、Agent、工具版本、錯誤首因與實際時間，重現最小失敗；不要只看最後一行 exit code。避免公開 secrets、內網 hostname、真實 log 或客戶原始碼。用交付基線區分環境問題、程式錯誤及相依版本問題。

## 4. 客戶導入與教育訓練
Discovery → inventory → baseline → pilot → template → training → controlled rollout → handover。訪談確認版本、網路、部署權責、資安與交付目標。PoC 選一個小型非正式專案，要求正常建置、拒絕未核准發布、錯誤可定位、rollback 驗收。建立 README、範例 Repo、常見錯誤、FAQ、owner 與移交流程，請開發團隊自行完成一次 Lab。量化指標用成功率、交付 lead time、queue time、失敗類型、復原時間、人工介入與完整稽核證據；未測量前不承諾百分比。官方：[ADO approvals](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/approvals)、[Trivy](https://trivy.dev/latest/docs/)。
