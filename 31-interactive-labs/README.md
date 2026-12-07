# 互動式技術實驗室｜CloudForge Interactive Knowledge Lab

保留原有實作知識庫，新增可視化流程、中文朗讀與異常情境。以下 SVG 提供循環動畫（若 GitBook 將動畫轉為靜態，仍可閱讀完整流程）；完整互動播放器另開網頁。所有內容為教學模擬，不連接真實基礎架構。

[開啟完整互動播放器](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/) · [HTML 原始碼（可下載後離線開啟）](https://github.com/viruskingkk/cloudforge-web/blob/main/demos/knowledge-lab/index.html)

操作：選擇課程 → 播放或逐步前進 → 切換異常 → 朗讀解說 → 自我驗收。語音由瀏覽器提供，支援情況依裝置而異。

## 01｜Kubernetes 流量轉發

![Kubernetes 流量轉發 動畫](../.gitbook/assets/lab-traffic.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#traffic) · [原技術章節](../08-containers/kubernetes.md)

1. 使用者發出 HTTP 請求。
2. 外部負載平衡器接收並轉送流量。
3. Ingress Controller 依 Host 與 Path 配對路由。
4. Service 與 EndpointSlice 提供可用後端；實際轉送視控制器和資料平面而定。
5. Ready Pod 承接請求並回傳結果。

**異常／替代情境：** Pod 1 NotReady：端點更新後，正常新流量改由 Ready Pod 2 承接；既有連線不保證無中斷。

**觀察指令（隔離 Lab）：**

```bash
kubectl get pods,svc,endpointslice -n demo
```

**自我驗收：** Readiness 失敗後應檢查什麼？ 答案：EndpointSlice 與 Pod readiness。

## 02｜Kubernetes 滾動更新與回滾

![Kubernetes 滾動更新與回滾 動畫](../.gitbook/assets/lab-rollout.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#rollout) · [原技術章節](../08-containers/k8s-troubleshooting.md)

1. 目前 v1 正常提供服務。
2. 修改 Deployment image，控制器建立新 ReplicaSet。
3. 依 maxSurge 與 maxUnavailable 逐步建立新 Pod。
4. 新 Pod 通過 readiness 後才能承接正常流量。
5. 逐步縮減舊副本，確認 rollout 完成。

**異常／替代情境：** v2 readiness 失敗：更新停滯，檢查 Events / logs；確認資料與配置相容後人工回滾，並驗證舊版本。

**觀察指令（隔離 Lab）：**

```bash
kubectl rollout status deployment/web -n demo
kubectl rollout history deployment/web -n demo
```

**自我驗收：** 更新是否一定會自動回滾？ 答案：不會，需有額外控制或操作。

## 03｜Kubernetes HPA 自動擴縮容

![Kubernetes HPA 自動擴縮容 動畫](../.gitbook/assets/lab-hpa.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#hpa) · [原技術章節](../08-containers/kubernetes.md)

1. Metrics API 提供 CPU 使用率資料。
2. HPA 比較當前平均利用率與目標。
3. 計算建議副本，套用上下限、容忍與穩定策略。
4. 更新 Deployment scale 子資源。
5. 調度新 Pod；Ready 後逐步承接流量。

**異常／替代情境：** Metrics 缺失時不能按此簡式計算；檢查 metrics API、資源 requests 與 HPA conditions。

**觀察指令（隔離 Lab）：**

```bash
kubectl get hpa -n demo
kubectl describe hpa web -n demo
```

**自我驗收：** CPU 利用率分母是什麼？ 答案：CPU requests。

## 04｜GitLab CI/CD 四環境交付

![GitLab CI/CD 四環境交付 動畫](../.gitbook/assets/lab-gitlab.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#gitlab) · [原技術章節](../15-git-ci/gitlab-ci.md)

1. 提交觸發 pipeline，依 rules 決定工作。
2. Runner 執行檢查及建置，失敗時停止。
3. 保存不可變 image digest 與測試結果。
4. 依環境權限部署及執行 smoke test。
5. 經核准後部署同一 image digest，必要時依相容性回復。

**異常／替代情境：** 測試失敗：禁止推進部署，保留測試證據；修正後重新執行 pipeline。

**觀察指令（隔離 Lab）：**

```bash
git rev-parse HEAD
kubectl rollout status deployment/web -n demo
```

**自我驗收：** 跨環境應重新建置 image 嗎？ 答案：優先晉升已驗證的相同 artifact。

## 05｜Argo CD GitOps 同步

![Argo CD GitOps 同步 動畫](../.gitbook/assets/lab-argocd.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#argocd) · [原技術章節](../16-gitops-iac/argocd.md)

1. Git 儲存期望狀態。
2. Argo CD 讀取 Git 與 live state。
3. 比較差異，標記 OutOfSync。
4. 依同步政策或核准執行 apply。
5. 檢查 Sync 與 Health；兩者是不同維度。

**異常／替代情境：** Sync 失敗：查看 Application conditions、事件、RBAC；修正 Git 或權限後重試，不盲目 prune。

**觀察指令（隔離 Lab）：**

```bash
argocd app get demo
argocd app diff demo
```

**自我驗收：** Synced 等於 Healthy 嗎？ 答案：不一定。

## 06｜Terraform 自助式 EKS

![Terraform 自助式 EKS 動畫](../.gitbook/assets/lab-terraform.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#terraform) · [原技術章節](../16-gitops-iac/terraform.md)

1. 選擇網路、節點規格與環境，產生參數。
2. 檢查格式、配置及 provider 初始化。
3. 產生 plan，檢查新增、修改、刪除。
4. 審核變更及成本、權限與風險。
5. 套用經審核的 plan，遠端 state 安全保存。

**異常／替代情境：** Plan 含非預期 destroy：停止審核；確認 state、resource address 與變更原因，不執行 apply。

**觀察指令（隔離 Lab）：**

```bash
terraform validate
terraform plan
```

**自我驗收：** 看到非預期 destroy 應怎樣做？ 答案：停止並審查變更。

## 07｜AWX 千台主機批次治理

![AWX 千台主機批次治理 動畫](../.gitbook/assets/lab-awx.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#awx) · [原技術章節](../16-gitops-iac/awx.md)

1. 依環境與角色建立主機群組。
2. Job Template 使用受控憑證與 Playbook。
3. 先執行小批 10 台並驗證結果。
4. 通過門檻才按批次處理其他主機，控制 concurrency。
5. 彙整成功、失敗與變更證據。

**異常／替代情境：** Canary 失敗超過停損門檻：中止後續批次，檢查主機與 Playbook，不自動全量重跑。

**觀察指令（隔離 Lab）：**

```bash
ansible-inventory --graph
ansible-playbook site.yml --check --limit canary
```

**自我驗收：** 為何先做 Canary？ 答案：降低大規模錯誤的影響範圍。

## 08｜MySQL 主從複寫與切換

![MySQL 主從複寫與切換 動畫](../.gitbook/assets/lab-mysql.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#mysql) · [原技術章節](../24-data-ha/mysql-ha.md)

1. 應用寫入 Primary。
2. 交易提交並記錄 binary log。
3. Replica 接收 binlog 事件。
4. 事件儲存於 relay log。
5. Replica 套用事件；異步複寫可能存在 lag。

**異常／替代情境：** Primary 故障：先隔離舊主，檢查候選副本 GTID 與 lag，核准升主並切換連線；可能遺失未複寫資料。

**觀察指令（隔離 Lab）：**

```bash
SHOW REPLICA STATUS\G
```

**自我驗收：** 異步複寫保證 RPO=0 嗎？ 答案：不保證。

## 09｜CDN Cache Hit / Miss

![CDN Cache Hit / Miss 動畫](../.gitbook/assets/lab-cdn.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#cdn) · [原技術章節](../14-network/cdn-waf.md)

1. 瀏覽器請求資源。
2. 邊緣節點接收請求並評估快取政策。
3. Cache Miss 時依 cache key 查無有效物件。
4. 轉送請求至 Origin，依回應標頭決定快取。
5. 回傳資源；後續符合條件的請求可直接命中。

**異常／替代情境：** Cache Hit：有效物件可由 Edge 直接回應，不需回源；個人化內容仍須依正確快取政策處理。

**觀察指令（隔離 Lab）：**

```bash
curl -I https://example.com/
```

**自我驗收：** Cache Hit 是否需要回源？ 答案：一般不需要。

## 10｜Prometheus 告警處理

![Prometheus 告警處理 動畫](../.gitbook/assets/lab-monitor.svg)

[開啟此課互動動畫](https://viruskingkk.github.io/cloudforge-web/demos/knowledge-lab/#monitor) · [原技術章節](../13-monitoring/prometheus.md)

1. Exporter 提供 metrics。
2. Prometheus 定期 scrape 並儲存時間序列。
3. 規則評估達條件且持續指定時間後 firing。
4. Alertmanager 分組、路由、抑制與通知。
5. 值班工程師查證、處理並記錄 RCA。

**異常／替代情境：** Scrape 失敗：檢查 target、網路與 exporter；可用 up 指標告警，但通知本身不等於故障根因。

**觀察指令（隔離 Lab）：**

```bash
curl -s http://localhost:9090/api/v1/targets
```

**自我驗收：** Alertmanager 負責計算 PromQL 嗎？ 答案：否，Prometheus 負責規則評估。
