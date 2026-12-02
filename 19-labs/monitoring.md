# Prometheus、Grafana、Alertmanager 整合 Lab

**目標：** 在個人電腦或隔離 VM 以 Docker Compose 啟動單機學習服務。對外 port：9090 / 3000 / 9093（僅綁 127.0.0.1）。

## 準備

安裝 Docker Engine/Desktop 與 Compose plugin，確認磁碟及 RAM。每個 Lab 使用獨立資料夾，一次只開一個相同 port 的服務。版本為示例系列、非最新保證，請核對 image availability、安全更新及 CPU 架構後再使用。正式環境固定 digest。

## 1. 建立配置

將下列內容存為 compose.yaml。若使用 LAB_PASSWORD 或 LAB_APP_PASSWORD，在本機 shell 設定各自的隨機密碼，例如 Bash：`export LAB_PASSWORD=$(openssl rand -hex 24)`、`export LAB_APP_PASSWORD=$(openssl rand -hex 24)`。不要公開密碼、env 或 `docker compose config` 完整輸出。

```yaml
services:
  prometheus:
    image: prom/prometheus:v3.5.0
    ports:
      - "127.0.0.1:9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - ./rules.yml:/etc/prometheus/rules.yml:ro
      - prometheus-data:/prometheus
  alertmanager:
    image: prom/alertmanager:v0.28.1
    ports:
      - "127.0.0.1:9093:9093"
    volumes:
      - ./alertmanager.yml:/etc/alertmanager/alertmanager.yml:ro
  grafana:
    image: grafana/grafana:12.1.0
    environment:
      GF_SECURITY_ADMIN_PASSWORD: ${LAB_PASSWORD:?Set LAB_PASSWORD}
    ports:
      - "127.0.0.1:3000:3000"
    volumes:
      - grafana-data:/var/lib/grafana
volumes:
  prometheus-data:
  grafana-data:

```

### prometheus.yml

```yaml
global:
  scrape_interval: 15s
rule_files:
  - /etc/prometheus/rules.yml
alerting:
  alertmanagers:
    - static_configs:
        - targets: ["alertmanager:9093"]
scrape_configs:
  - job_name: prometheus
    static_configs:
      - targets: ["localhost:9090"]

```

### rules.yml

```yaml
groups:
  - name: lab
    rules:
      - alert: HandbookLabTest
        expr: vector(1)
        for: 1m
        labels:
          severity: info
        annotations:
          summary: "Synthetic Lab alert only"

```

### alertmanager.yml

```yaml
route:
  receiver: lab
receivers:
  - name: lab

```

## 2. 啟動與驗證

```bash
docker compose config -q
docker compose up -d
docker compose ps
docker compose logs --tail 30
curl -fsS http://127.0.0.1:9090/-/ready
curl -fsS http://127.0.0.1:9093/-/ready
curl -fsS http://127.0.0.1:3000/api/health
```

服務可能需等待初始化。若未就緒，先檢查容器日誌、資源、port 及設定，再重試。不要用無條件重啟代替排障。

## 3. 日常與停止

```bash
docker compose ps
docker compose logs --tail 50 prometheus
docker compose stop
docker compose start
```

`docker compose down` 移除容器及預設網路但通常保留 named volumes；`docker compose down -v` 會移除資料卷，只能在確認是可刪 Lab 資料時使用。資料服務先備份還原驗證；Redis/Valkey 範例的環境變數及程序參數不是正式 secret 管理方式。

## 4. 正式環境差異

單節點 Lab 不具 HA。正式部署須設計認證、TLS、網路隔離、容量、備份、告警、故障切換、版本升級及測試；K8s 請參考各產品文章的 Operator/chart 路徑。

**驗證狀態：** 文件範例，尚未在本次工作啟動實際容器。
