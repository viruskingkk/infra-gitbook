# Kubernetes Deployment + Service + ConfigMap Lab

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
