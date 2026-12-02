# Kubernetes Deployment + Service + ConfigMap Lab

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| ConfigMap | ConfigMap | Kubernetes 非敏感配置資料資源。 | 應用設定檔。 |
| Deployment | Deployment | 管理無狀態應用副本及滾動更新的 Kubernetes 資源。 | 兩個 Web Pod。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Namespace | Namespace | 叢集內資源的邏輯命名範圍。 | 可搭配 RBAC/Quota 隔離，但非完整硬安全邊界。 |
| NetworkPolicy | NetworkPolicy | Kubernetes Pod 流量政策；須 CNI 支援才能執行。 | 限制 App 只能連指定 DB。 |
| PDB | Pod Disruption Budget | Pod 自願性中斷預算；限制特定驅逐操作的同時中斷量。 | 維護 drain 時保留可用副本，不防所有故障。 |
| Rollout | Rollout | 部署更新逐步推進的過程。 | kubectl rollout status 檢查進度。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


**僅限隔離測試叢集。** 先確認 context，建立 handbook-lab namespace。以下為無狀態服務範例，不應照搬給 DB。

```bash
kubectl config current-context
kubectl create namespace handbook-lab
```
 
將下列存為 web.yaml：

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: web-page
  namespace: handbook-lab
data:
  index.html: |
    <h1>Albert's Tech Handbook Lab</h1>
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: demo-web
  namespace: handbook-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: demo-web
  template:
    metadata:
      labels:
        app: demo-web
    spec:
      containers:
        - name: nginx
          image: nginx:1.28-alpine
          ports:
            - containerPort: 80
          readinessProbe:
            httpGet:
              path: /
              port: 80
          livenessProbe:
            httpGet:
              path: /
              port: 80
          resources:
            requests:
              cpu: 50m
              memory: 32Mi
            limits:
              cpu: 200m
              memory: 128Mi
          volumeMounts:
            - name: page
              mountPath: /usr/share/nginx/html
              readOnly: true
      volumes:
        - name: page
          configMap:
            name: web-page
---
apiVersion: v1
kind: Service
metadata:
  name: demo-web
  namespace: handbook-lab
spec:
  selector:
    app: demo-web
  ports:
    - port: 80
      targetPort: 80

```
```bash
kubectl apply --dry-run=client -f web.yaml
kubectl apply -f web.yaml
kubectl -n handbook-lab rollout status deployment/demo-web --timeout=120s
kubectl -n handbook-lab get pods,svc
kubectl -n handbook-lab port-forward svc/demo-web 8080:80
```

另開終端執行 `curl http://127.0.0.1:8080`。調整 ConfigMap 後，掛載內容更新非瞬時，若需可靠版本化發布請使用 Git/Helm/Kustomize 與 rollout。正式依 security baseline 評估非 root image、securityContext、NetworkPolicy、PDB、Ingress/TLS。範例尚未在本次工作實際啟動 K8s。
