# Classic 與 YAML Pipeline：模板化、四環境部署、簽核與回滾

> 公開教學與隔離 Lab。實際版本、授權、網路、憑證與正式環境權限須先確認；下列並非特定客戶實際部署紀錄。

## 1. 名詞備註
Stage 是階段；Job 是同一執行代理上的工作集合；Step 是單一動作；Task 是封裝好的動作。Deployment job 記錄針對環境的部署；Environment 是部署目標治理及歷史記錄的資源。Classic 的 Deployment Group 是另一種部署目標管理方式，不應直接等同 YAML Environment。

| 面向 | Classic | YAML |
|---|---|---|
| 定義 | UI 設定 Build/Release | Git 版本化配置 |
| 重用 | Task group 等依版本支援 | templates / parameters |
| 核准 | Classic release pre/post approvals、gates 等 | Environment/resource approvals and checks |
| 遷移 | 先留存既有定義、變數、agent/task | 平行建立 YAML 並比對輸出 |

## 2. 完整流程
```mermaid
flowchart LR
 B["Build once"] --> D["Dev"]
 D --> T["Test"]
 T --> U["UAT + approval"]
 U --> P["Prod + approval"]
 P --> S{"Smoke test"}
 S -->|pass| E["Record release"]
 S -->|fail| R["Stop / approved rollback"]
```

YAML approvals and checks 由資源 owner 在管理 UI 設定，不是讓開發者自行修改 YAML 來批准自己。依 Services/Server 版本核對支援項目。Classic pipeline 的核准、gate 與 YAML checks 不應當作相同設定。

## 3. 可複製的 YAML Lab
下載 [azure-pipelines.yml](https://github.com/viruskingkk/infra-gitbook/blob/main/30-azure-devops/examples/azure-pipelines.yml) 與同目錄 templates/deploy.yml，放在獨立 Azure Repos 測試庫根目錄，並在 Project Settings 建立 Lab-Linux self-hosted pool，授權 pipeline，建立四個名為 lab-dev、lab-test、lab-uat、lab-prod 的空環境（不要使用真正 PROD）。需要 Linux Bash、Python 不必要、sha256sum 及相容的內建 artifact tasks。Pipeline 不部署任何真實服務，只建立並驗證示範文字產物。
```yaml
- stage: UAT
  dependsOn: Test
  jobs:
  - template: templates/deploy.yml
    parameters:
      environment: lab-uat
```

範例採 PublishBuildArtifacts@1 / DownloadBuildArtifacts@0（Build Artifact），而不是只支援 Services 的 Pipeline Artifact tasks；仍須驗證 Server 版本及儲存支援。Deployment job 關閉自動下載並明確下載 current run 的 artifact。

## 4. Console 設定與驗收
在 Pipelines → Environments 開啟 lab-uat/lab-prod（UI 視版本），設定 Approvals and checks、核准人與是否允許自我核准，並限制 pipeline permissions。Repo main 設 branch policy；資源 owner 設 service connection、pool 權限及核准。試跑驗收：DEV/Test 通過後，UAT 等待核准；拒絕不進入後續正常 stage；接受後 PROD 再次等待；四次驗證均得到同一 SHA256。修改 build artifact 或 checksum 時應失敗；真實情境還須以受控簽章或可信 metadata 保護 integrity，不能僅信任同來源的 hash。
  
## 5. 回滾與 Classic 遷移
以舊 pipeline 的輸入、task 版本、Agent OS、輸出檔、配置、簽核、rollback 清單為 baseline。平行執行新 YAML，驗證 artifact 的業務等價性（不一定每個 binary byte 相同，尤其非決定性 build）。切換時停舊觸發器、保留舊定義與已核准 artifact。部署失敗不得重新 build 舊版冒充原產物；選前次已驗證產物、檢查 DB schema 相容性及設定再回復。此 Lab 尚未在 ADO 執行。

官方：[Approvals and checks](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/approvals)、[Environments](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/environments)、[Build artifacts](https://learn.microsoft.com/en-us/azure/devops/pipelines/artifacts/build-artifacts)。
