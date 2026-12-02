# 基礎架構維運手冊｜事件排查與實作 runbook

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Runbook | Runbook | 操作手冊；記載症狀、步驟、驗收與回復方法。 | 值班人員依手冊處理告警。 |
| Kernel | Kernel | 作業系統核心；管理 CPU、記憶體、裝置及網路。 | sysctl 調整部分核心參數，需先驗證。 |
| Pod | Pod | Kubernetes 最小調度單位，可含一個或多個容器。 | 同 Pod 容器共享網路 namespace。 |
| Control Plane | Control Plane | 控制平面；管理 API、調度及叢集期望狀態。 | API Server、scheduler、controller、etcd。 |
| Service | Kubernetes Service | 提供穩定的網路存取與後端選取。 | selector 找到相符 Pod。 |
| CNI | Container Network Interface | 容器網路介面規格；外掛配置 Pod 網路。 | Cilium、Calico 等。 |
| HA | High Availability | 高可用；藉由冗餘與切換減少單點故障。 | 兩台跨故障域的服務節點，不等於備份。 |
| systemd | systemd | Linux 服務與系統管理元件。 | systemctl 查服務、journalctl 查日誌。 |
| K8s | Kubernetes | 容器編排平台；K 與 s 中間有八個字母。 | 管理 Pod、部署、擴縮及服務入口。 |
| Registry | Container registry | 映像倉庫；存放與分發容器 image。 | Harbor、ECR。 |
| Node | Node | Kubernetes 工作節點或叢集節點。 | 實體機或 VM。 |
| etcd | etcd | 分散式鍵值資料庫；Kubernetes 常用其保存控制平面狀態。 | etcd 備份不含所有 PV 資料。 |
| kubelet | kubelet | Kubernetes node agent；確保 Pod 容器按規格執行。 | 節點 NotReady 時檢查 kubelet。 |
| limits | Resource limits | 資源上限；CPU 與記憶體限制效果不同。 | CPU 可能 throttling、記憶體可能 OOM。 |
| SAN | Storage Area Network | 儲存區域網路；通常提供區塊儲存。 | iSCSI 或 Fibre Channel LUN。 |
| cgroup | Control group | Linux 核心管理程序群組資源的機制。 | 容器 CPU、記憶體限制。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


這份手冊涵蓋四種工單：接入結構化日誌、建立裸機 Kubernetes、輪替 TLS 憑證、部署後調整 Linux Kernel。附錄保留原始 HTTP Timing 筆記。

## 1. Nginx JSON access log 與上游延遲排查

將下列內容放進 Nginx 的 `http {}`，例如 Ubuntu 的 `/etc/nginx/conf.d/00-access-json.conf`。如個別 `server {}` 或 `location {}` 有自己的 `access_log`，在該層明確選用 `access_json`。`escape=json` 會處理 User-Agent 等欄位內的引號和控制字元。

```nginx
map $status $json_status {
    ~^[1-9][0-9][0-9]$ $status;
    default 0;
}

log_format access_json escape=json
    '{'
    '"@timestamp":"$time_iso8601",'
    '"request_id":"$request_id",'
    '"remote_addr":"$remote_addr",'
    '"host":"$host",'
    '"method":"$request_method",'
    '"uri":"$uri",'
    '"status":$json_status,'
    '"body_bytes_sent":$body_bytes_sent,'
    '"request_time_s":$request_time,'
    '"upstream_addr":"$upstream_addr",'
    '"upstream_status":"$upstream_status",'
    '"upstream_connect_time_s":"$upstream_connect_time",'
    '"upstream_header_time_s":"$upstream_header_time",'
    '"upstream_response_time_s":"$upstream_response_time",'
    '"user_agent":"$http_user_agent"'
    '}';

access_log /var/log/nginx/access.json access_json;
```

在各 `proxy_pass` 所在的 `location` 一起設定 `proxy_set_header X-Request-ID $request_id;`，下游需實際寫入相同 ID 才能串接日誌。若服務前已有負責產生 request ID 的可信閘道，依信任邊界決定是否沿用其 ID。若前面有 CDN 或 LB，先確認可信代理來源與 Real IP 設定，再用 `remote_addr` 做客戶端 IP 分析。

- `status` 是 Nginx 記錄的狀態。若來源值不是標準三位數狀態碼，使用 0 保持 JSON 型別一致。上游欄位保留字串，可能是 `-`，也可能包含多次上游嘗試。收集端解析後再衍生數值欄位，保留原始順序供排查。
- `request_time_s` 涵蓋 Nginx 從讀取請求到完成處理的時間。高值也可能來自慢速上傳、下載或 WebSocket 長連線。先比較上游 connect、header 和 response 時間，再對照應用與 LB。
- 日誌採欄位白名單。範例省略 Authorization、Cookie、完整 request line、query string 與 Referer。若 URI path 內含 token 或個資，也要在採集前遮罩或改記錄路由模板。

```bash
sudo nginx -t && sudo systemctl reload nginx
# 用實際測試入口與 hostname 送一筆請求，再檢查最新一筆 JSON。
sudo tail -n 1 /var/log/nginx/access.json | jq -e '
  ((.status | type) == "number")
  and ((.request_time_s | type) == "number")
  and ((.upstream_response_time_s | type) == "string")
  and (has("authorization") | not)'
```

Fluent Bit 採集時可用 Tail input 搭配 JSON parser，以 parser 的時間設定讀取 `@timestamp`，並用持久化位置保存 Tail DB。先喂一筆 200 和一筆經由 proxy 的失敗請求，再到 Kibana 查 `request_id`、狀態與 upstream 欄位。若使用現有 Fluent Bit → Logstash → Elasticsearch 鏈路，確認 JSON 只解析一次，並預先定義數字欄位的 mapping。

參考：[Nginx log module](https://nginx.org/en/docs/http/ngx_http_log_module.html)、[Nginx upstream variables](https://nginx.org/en/docs/http/ngx_http_upstream_module.html)

### 從客戶端拆 DNS、TCP、TLS、TTFB

```bash
curl --silent --show-error --output /dev/null \
  --write-out 'http=%{http_code}\nremote_ip=%{remote_ip}\ndns=%{time_namelookup}\ntcp=%{time_connect}\ntls=%{time_appconnect}\npretransfer=%{time_pretransfer}\nttfb=%{time_starttransfer}\ntotal=%{time_total}\n' \
  'https://app.example.com/healthz'
```

以單次 HTTPS、直接連線、無重新導向、無連線重用來看，`tcp - dns` 是建立 TCP 的時間，`tls - tcp` 是 TLS 握手區段，`ttfb - pretransfer` 包含送出請求與等待首個回應的時間，`total - ttfb` 則是首個回應到傳完的時間。TTFB 要和同一筆請求的 Nginx upstream header 時間一起判讀。

## 2. Ubuntu 裸機初始化與 kubeadm + containerd + Calico

以下適用於 Ubuntu 22.04／24.04 新節點的安裝流程。原筆記 Kubernetes 1.31 已結束維護。安裝前先選仍受支援的 Kubernetes minor 與 Calico 相容版本，並核對 CRI 版本與 cgroup 設定。Production HA 另需穩定的 API endpoint（VIP 或 LB）、多 control-plane，以及 etcd 備份與還原演練。

### 2.1 每台機器先做裸機驗收

```bash
hostnamectl --static
ip -br addr
ip route
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt --fstab --types swap
swapon --show
timedatectl status
sudo ss -lntup
```

- 時間同步使用現有的 timesyncd 或 Chrony。若採用 Chrony，使用 `chronyc tracking` 和 `chronyc sources -v` 驗收。避免同時啟動兩個 NTP client。
- 先核對 Node、Pod、Service 與 VPN 路由的 CIDR。特別留意原案 `192.168.0.0/16` 可能涵蓋常見地端網段。Calico 安裝資源的 IP pool 要與選定的 Pod CIDR 一致。
- 防火牆依 Kubernetes、Calico mode 和節點間信任邊界放行。需要 BGP、VXLAN、IP-in-IP 或 IPv6 時，依實際拓樸新增規則。Rook-Ceph 的候選磁碟先盤點掛載、檔案系統與既有資料。
- 本例採用 kubelet 預設的停用 swap 路線。若 `/etc/fstab` 有開機掛載 swap，先備份後修改對應條目，再檢查是否另有 systemd swap unit 或 zram 來源。記憶體吃緊的既有節點需先確認容量。

### 2.2 安裝 containerd 與 Kubernetes 套件

在新主機執行。既有 containerd 有 registry mirror、runtime class 或已運行的容器時，先備份並合併既有設定。

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl gpg containerd
sudo swapoff -a

printf '%s\n' overlay br_netfilter | sudo tee /etc/modules-load.d/k8s.conf
sudo modprobe overlay
sudo modprobe br_netfilter

sudo tee /etc/sysctl.d/90-kubeadm-network.conf >/dev/null <<'EOF'
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF
sudo sysctl -p /etc/sysctl.d/90-kubeadm-network.conf
containerd --version
```

透過 `containerd config default` 取得同版本設定範本。用 `sudoedit /etc/containerd/config.toml` 合併下表的設定，並從 `disabled_plugins` 移除 `cri`（若原本存在）。設定完成後執行 `sudo systemctl enable containerd`、`sudo systemctl restart containerd`，再用 `sudo ctr plugins ls` 確認 CRI 插件狀態為 `ok`。

| containerd | 在對應 TOML table 設定 `SystemdCgroup = true` |
|---|---|
| 1.x | `[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc.options]` |
| 2.x | `[plugins."io.containerd.cri.v1.runtime".containerd.runtimes.runc.options]` |

以下區塊要求輸入已核對相容性的 Kubernetes minor 與該來源中三個套件共用的完整 APT 版本。先執行到 `apt-cache madison` 即可查可用版本。

```bash
bash <<'BASH'
set -euo pipefail
read -rp 'Kubernetes minor，例如 v1.xx：' k8s_minor </dev/tty
[[ $k8s_minor =~ ^v1\.[0-9]+$ ]]
repo="https://pkgs.k8s.io/core:/stable:/${k8s_minor}/deb"
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL "$repo/Release.key" |
    sudo gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
sudo chmod 0644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg
printf 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] %s/ /\n' "$repo" |
    sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
apt-cache madison kubeadm kubelet kubectl
read -rp '完整 APT 版本：' k8s_pkg_version </dev/tty
[[ $k8s_pkg_version == "${k8s_minor#v}".* ]]
sudo apt-get install -y "kubelet=$k8s_pkg_version" \
    "kubeadm=$k8s_pkg_version" "kubectl=$k8s_pkg_version"
sudo apt-mark hold kubelet kubeadm kubectl
BASH
```

### 2.3 選擇 control plane 或 worker

在 control plane 將 `POD_CIDR` 設為已核對的網段，`CALICO_MANIFEST` 設為審閱後的本機 manifest 路徑。這裡的安裝包是一份可由 `kubectl apply` 套用的完整 Calico manifest，依該版本官方文件取得並核對內容與版本。HA 叢集首次 init 要加上 `--control-plane-endpoint`。

```bash
(
  set -euo pipefail
  : "${POD_CIDR:?請先 export 已確認的 POD_CIDR}"
  : "${CALICO_MANIFEST:?請先 export 審閱過的 CALICO_MANIFEST 路徑}"
  test -s "$CALICO_MANIFEST"
  sudo test ! -e /etc/kubernetes/admin.conf
  sudo kubeadm init --pod-network-cidr="$POD_CIDR" \
    --cri-socket=unix:///run/containerd/containerd.sock
  sudo kubectl --kubeconfig=/etc/kubernetes/admin.conf apply -f "$CALICO_MANIFEST"
  sudo kubectl --kubeconfig=/etc/kubernetes/admin.conf get nodes -o wide
  sudo kubectl --kubeconfig=/etc/kubernetes/admin.conf get pods -A
)
```

Worker 完成前置作業後，由 control plane 用 `sudo kubeadm token create --print-join-command` 取得有效的 join 指令，在 worker 以 root 執行，保留 CA hash 驗證。若機器有多個 runtime，再明確指定相同的 CRI socket。Calico 失敗時，檢查已存在的 control plane 與 CNI events，修正後重套 manifest。

驗收包含 `kubectl get nodes` 全部 Ready、CoreDNS Running、不同節點上的 Pod 能互通，以及 Pod 能解析 Service DNS。HA 還需逐一驗證 LB 後端切換；BGP 模式需檢查鄰居確實建立、路由有正確公布。若需要限制 journald 容量，依磁碟與留存需求配置 `SystemMaxUse`、`SystemKeepFree`，並用 `journalctl --disk-usage` 驗證。

參考：[kubeadm 安裝](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)、[containerd 設定](https://kubernetes.io/docs/setup/production-environment/container-runtimes/)、[kubeadm 建叢集](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/)、[Kubernetes 版本支援](https://kubernetes.io/releases/patch-releases/)、[Calico 系統需求](https://docs.tigera.io/calico/latest/getting-started/kubernetes/requirements)

## 3. Let's Encrypt wildcard 憑證、Cloudflare DNS-01 與 GCP LB

### 3.1 申請與 Nginx 續期

Ubuntu APT 安裝範例。若主機已有 snap 版 Certbot，沿用現有安裝方式並確認相同環境能載入 Cloudflare plugin。

```bash
sudo apt-get install -y certbot python3-certbot-dns-cloudflare
sudo certbot plugins

sudo install -d -m 0700 /etc/letsencrypt/secrets
file=/etc/letsencrypt/secrets/cloudflare.ini
sudo sh -c 'umask 077; test -e "$1" || : > "$1"' sh "$file"
sudo chmod 0600 "$file"
sudoedit "$file"
```

在該檔填入 `dns_cloudflare_api_token = REPLACE_WITH_ZONE_SCOPED_TOKEN`。替換成僅授予指定 zone 的 `Zone:DNS:Edit` Token。若筆記、Git 或聊天曾含 Global API Key，到 Cloudflare 輪替該 Key，並更新還在使用舊 Key 的自動化工作。

```bash
sudo certbot certonly --dns-cloudflare \
  --dns-cloudflare-credentials /etc/letsencrypt/secrets/cloudflare.ini \
  --dns-cloudflare-propagation-seconds 60 \
  --cert-name example.com -d example.com -d '*.example.com'
```

Nginx 的 TLS vhost 讀取穩定的 `live` 路徑。在此範例中，部署 hook 只處理該張憑證。

```nginx
ssl_certificate /etc/letsencrypt/live/example.com/fullchain.pem;
ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;
```

```bash
sudo nginx -t && sudo systemctl reload nginx
sudo install -d -m 0755 /etc/letsencrypt/renewal-hooks/deploy
sudo tee /etc/letsencrypt/renewal-hooks/deploy/10-nginx-reload >/dev/null <<'EOF'
#!/bin/sh
set -eu
[ "$RENEWED_LINEAGE" = /etc/letsencrypt/live/example.com ] || exit 0
nginx -t
systemctl reload nginx
EOF
sudo chmod 0755 /etc/letsencrypt/renewal-hooks/deploy/10-nginx-reload
sudo certbot renew --cert-name example.com --dry-run --run-deploy-hooks
systemctl list-timers --all | grep -E 'certbot|snap.certbot'
```

`--run-deploy-hooks` 可驗收 hook，成功時會用目前的正式 lineage 跑 reload。若續期測試失敗，先看 DNS 權限、TXT 傳播與 Certbot 記錄。憑證上線後，從一台外部主機確認 TLS 終點實際送出的憑證。

```bash
openssl s_client -connect app.example.com:443 -servername app.example.com \
  -verify_hostname app.example.com -verify_return_error </dev/null |
  openssl x509 -noout -subject -issuer -serial -dates
```

### 3.2 GCP 全域 HTTPS Proxy 換證

適用於 **global target HTTPS proxy + Compute Engine self-managed SSL certificates**。Certificate Manager 的 certificate map、區域 LB 及自動管理憑證各有不同流程。執行前先確認該 proxy 的管理來源，若由 IaC 管理，將證書切換寫回其宣告。

```bash
gcloud compute target-https-proxies describe "$PROXY" --global \
  --project="$PROJECT" --format='yaml(sslCertificates,certificateMap)'
```

先把完整的舊憑證名稱清單存成 `OLD_CERTS`（逗號分隔），把正式要保留的其他憑證加上 `NEW_CERT` 組成 `NEXT_CERTS`。先核對 SAN 與到期日，確認新憑證和私鑰是一對。以下命令需由能讀取對應檔案且已配置 GCP 身分的受控執行環境執行。

```bash
(
  set -euo pipefail
  : "${PROJECT:?設定 GCP project}" "${PROXY:?設定 proxy 名稱}"
  : "${NEW_CERT:?設定新的憑證資源名稱}" "${NEXT_CERTS:?設定完整的新清單}"
  : "${OLD_CERTS:?保存完整的舊清單}"
  gcloud compute ssl-certificates create "$NEW_CERT" --global --project="$PROJECT" \
    --certificate=/etc/letsencrypt/live/example.com/fullchain.pem \
    --private-key=/etc/letsencrypt/live/example.com/privkey.pem
  gcloud compute target-https-proxies update "$PROXY" --global \
    --project="$PROJECT" --ssl-certificates="$NEXT_CERTS"
)
```

`--ssl-certificates` 會套用整份清單。逐一用 SNI 驗證所有受影響的公開 hostname 及新憑證 serial。若外部入口前面還有 CDN，測 origin／LB 時用該 LB IP 當連線目標，並維持正確的 SNI、hostname 驗證。若需要回復，執行 `gcloud compute target-https-proxies update "$PROXY" --global --project="$PROJECT" --ssl-certificates="$OLD_CERTS"`。保留舊憑證直到新憑證傳播完成且驗收通過。

參考：[Certbot 使用手冊](https://eff-certbot.readthedocs.io/en/stable/using.html)、[Cloudflare DNS plugin](https://certbot-dns-cloudflare.readthedocs.io/en/stable/index.html)、[Cloudflare Global API Key](https://developers.cloudflare.com/fundamentals/api/get-started/keys/)、[GCP HTTPS Proxy 更新](https://docs.cloud.google.com/sdk/gcloud/reference/compute/target-https-proxies/update)

## 4. 服務部署後的 Linux Kernel 調優

先取尖峰流量下的基線，再挑一台節點修改。與前一份裸機初始化腳本相比，這階段要用運行中的數據判斷要調哪一項。

| 看到的現象 | 先量什麼 | 對應做法 |
|---|---|---|
| Nginx／TCP 建連尖峰逾時 | `nstat -az` 的 ListenOverflows、ListenDrops、SyncookiesSent 增量，`ss -lnt` 的 listener queue | 同時檢查應用的 accept 速度和 listen backlog。用 `somaxconn` 調高已完成握手的佇列上限，需要時再調半開連線的 `tcp_max_syn_backlog` |
| NAT／K8s 節點 conntrack 接近滿載 | `nf_conntrack_count / nf_conntrack_max`、Kernel 的 `table full` 訊息、Slab 記憶體 | 確認峰值與記憶體餘裕再增加 conntrack 容量，並檢查代理或 CNI 是否會寫回設定 |
| `Too many open files` | `/proc/<PID>/limits`、程序 FD 使用量、`systemctl show <unit> -p LimitNOFILE` | 先看 FD 是否持續成長、是否為洩漏。systemd 服務用 unit drop-in 設定 `LimitNOFILE`，並在服務重啟後檢查實際程序限制 |
| BGP／雙網卡回程路由不對稱 | 多張 routing table、`ip route get`、介面與 `all.rp_filter` | 依 CNI 與介面需求評估 loose mode。Linux 用 `all` 與介面設定中的較大值，需一起核對 |
| 特定 DB 文件要求 `vm.max_map_count` | 程序的記憶體映射數與產品要求 | 設在跑該服務的節點，讀回驗證。全機 `overcommit_memory`、`swappiness` 各自依 workload 評估 |

### 4.1 開機後執行與回復

從 [GitHub 取得 `kernel-tune.sh`](https://github.com/viruskingkk/infra-gitbook/blob/main/19-labs/scripts/kernel-tune.sh)，或將下面原始碼存為該檔。預設 `check` 可讀取當前值與監測資料。下面的數值只用來說明參數格式，應先依現值與負載決定目標。

```bash
bash kernel-tune.sh check
sudo bash kernel-tune.sh apply backlog 8192 4096
# conntrack 只在確認壓力來源後另做一輪
sudo bash kernel-tune.sh apply conntrack 524288
# 使用實際輸出的快照路徑
sudo bash kernel-tune.sh rollback /var/lib/kernel-tune/change.XXXXXXXX
```

套用時會記錄調整前的值，逐項寫入並讀回。若某一項寫入或讀回失敗，嘗試回復本次變更。如果參數已被其他操作改成不同的值，回復會跳過該項並回傳錯誤。這個腳本只調高所選參數，只影響執行中的 Kernel。

用同等流量比較前後的 P95／P99、逾時、ListenDrops 的增量和 Slab 記憶體。回復 conntrack 前，也要看目前連線數是否會超過原上限。效果符合預期、確認沒有其他設定管理來源覆寫後，再把已驗證的 `key = value` 納入受版本控管的單一 `/etc/sysctl.d/90-service-capacity.conf`，用 `sudo sysctl -p /etc/sysctl.d/90-service-capacity.conf` 套用並在重開機後讀回。持久化後要回復時，同步撤回該檔的對應設定，再回復執行中數值。

參考：[Linux IP sysctl](https://docs.kernel.org/networking/ip-sysctl.html)、[Linux conntrack sysctl](https://docs.kernel.org/networking/nf_conntrack-sysctl.html)

### 4.2 Kernel 調優腳本原始碼

```bash
#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

usage() {
    cat <<'HELP'
用法
  bash kernel-tune.sh check
  sudo bash kernel-tune.sh apply backlog SOMAXCONN SYN_BACKLOG
  sudo bash kernel-tune.sh apply conntrack MAX_ENTRIES
  sudo bash kernel-tune.sh rollback /var/lib/kernel-tune/change.XXXXXXXX
HELP
}

check() {
    uname -r
    sysctl net.core.somaxconn net.ipv4.tcp_max_syn_backlog
    for key in net.netfilter.nf_conntrack_count net.netfilter.nf_conntrack_max; do
        sysctl "$key" 2>/dev/null || :
    done
    if command -v nstat >/dev/null; then
        nstat -az TcpExtListenOverflows TcpExtListenDrops TcpExtSyncookiesSent
    fi
    if command -v ss >/dev/null; then ss -lnt; fi
}

require_root() {
    if (( EUID != 0 )); then
        echo '這個操作需要 root 權限。' >&2
        exit 1
    fi
}

validate_entry() {
    local key=$1 value=$2
    case "$key" in
        net.core.somaxconn|net.ipv4.tcp_max_syn_backlog|net.netfilter.nf_conntrack_max) ;;
        *) return 1 ;;
    esac
    [[ $value =~ ^[1-9][0-9]{0,9}$ ]] && (( value <= 2147483647 ))
}

restore_snapshot() {
    local snapshot=$1 key previous target extra current failed=0
    while read -r key previous target extra; do
        if ! validate_entry "$key" "$previous" ||
           ! validate_entry "$key" "$target" || [[ -n $extra ]]; then
            echo "快照格式錯誤：$snapshot" >&2
            return 1
        fi
        if ! current=$(sysctl -n "$key"); then
            failed=1
        elif [[ $current == "$previous" ]]; then
            continue
        elif [[ $current == "$target" ]]; then
            sysctl -w "$key=$previous" || failed=1
        else
            echo "略過 $key，現值 $current 已被其他操作修改。" >&2
            failed=1
        fi
    done < "$snapshot/values.tsv"
    return "$failed"
}

case "${1:-}" in
    check) [[ $# == 1 ]] || { usage; exit 2; }; check; exit ;;
    apply)
        case "${2:-}" in
            backlog)
                [[ $# == 4 ]] || { usage; exit 2; }
                keys=(net.core.somaxconn net.ipv4.tcp_max_syn_backlog)
                targets=("$3" "$4")
                ;;
            conntrack)
                [[ $# == 3 ]] || { usage; exit 2; }
                keys=(net.netfilter.nf_conntrack_max)
                targets=("$3")
                ;;
            *) usage; exit 2 ;;
        esac
        ;;
    rollback) [[ $# == 2 ]] || { usage; exit 2; } ;;
    *) usage; exit 2 ;;
esac

require_root
state_dir=/var/lib/kernel-tune
install -d -m 0700 "$state_dir"
exec 9>"$state_dir/.lock"
flock -n 9 || { echo '已有調優或回復作業在執行。' >&2; exit 1; }

if [[ $1 == rollback ]]; then
    snapshot=$2
    name=${snapshot#"$state_dir/"}
    if [[ $snapshot != "$state_dir/$name" || ! $name =~ ^change\.[[:alnum:]]{8}$ ||
          ! -s $snapshot/values.tsv ]]; then
        echo '請提供腳本產生的快照目錄。' >&2
        exit 2
    fi
    restore_snapshot "$snapshot"
    exit
fi

entries=()
for i in "${!keys[@]}"; do
    key=${keys[i]}
    target=${targets[i]}
    validate_entry "$key" "$target" || { echo "$key 數值無效。" >&2; exit 2; }
    previous=$(sysctl -n "$key")
    validate_entry "$key" "$previous" || { echo "$key 現值無效。" >&2; exit 1; }
    if (( target < previous )); then
        echo "$key 目前為 $previous，這個腳本只做調高。" >&2
        exit 2
    fi
    entries+=("$key $previous $target")
done

snapshot=$(mktemp -d "$state_dir/change.XXXXXXXX")
printf '%s\n' "${entries[@]}" > "$snapshot/values.tsv"
echo "快照目錄：$snapshot"

for i in "${!keys[@]}"; do
    key=${keys[i]}
    target=${targets[i]}
    if ! sysctl -w "$key=$target" ||
       ! current=$(sysctl -n "$key") || [[ $current != "$target" ]]; then
        echo "套用或讀回失敗，回復快照：$snapshot" >&2
        restore_snapshot "$snapshot" || echo '部分參數需要人工核對。' >&2
        exit 1
    fi
done

echo "回復指令：sudo bash kernel-tune.sh rollback $snapshot"
```

## 附錄｜原始 HTTP Timing 筆記

保留附件原文。上方第 1 節提供可直接操作的 curl 版本。

```text
\#!/usr/bin/env python

\# coding: utf-8

\# References:

\# man curl

\# https\://curl.haxx.se/libcurl/c/curl_easy_getinfo.html

\# https\://curl.haxx.se/libcurl/c/easy_getinfo_options.html

\# http\://blog.kenweiner.com/2014/11/http-request-timings-with-curl.html



from \_\_future\_\_ import print_function



import os

import json

import sys

import logging

import tempfile

import subprocess





\_\_version\_\_ = '1.2.1'



PY3 = sys.version_info >= (3,)

if PY3:

    xrange = range





\# Env class is copied from https\://github.com/reorx/getenv/blob/master/getenv.py

class Env(object):

    prefix = 'HTTPSTAT'

    \_instances = []



    def \_\_init\_\_(self, key):

        self.key = key.format(prefix=self.prefix)

        Env.\_instances.append(self)



    def get(self, default=None):

        return os.environ.get(self.key, default)





ENV_SHOW_BODY = Env('{prefix}\_SHOW_BODY')

ENV_SHOW_IP = Env('{prefix}\_SHOW_IP')

ENV_SHOW_SPEED = Env('{prefix}\_SHOW_SPEED')

ENV_SAVE_BODY = Env('{prefix}\_SAVE_BODY')

ENV_CURL_BIN = Env('{prefix}\_CURL_BIN')

ENV_DEBUG = Env('{prefix}\_DEBUG')





curl_format = """{

"time_namelookup": %{time_namelookup},

"time_connect": %{time_connect},

"time_appconnect": %{time_appconnect},

"time_pretransfer": %{time_pretransfer},

"time_redirect": %{time_redirect},

"time_starttransfer": %{time_starttransfer},

"time_total": %{time_total},

"speed_download": %{speed_download},

"speed_upload": %{speed_upload},

"remote_ip": "%{remote_ip}",

"remote_port": "%{remote_port}",

"local_ip": "%{local_ip}",

"local_port": "%{local_port}"

}"""



https_template = """

  DNS Lookup   TCP Connection   TLS Handshake   Server Processing   Content Transfer

[   {a0000}  |     {a0001}    |    {a0002}    |      {a0003}      |      {a0004}     ]

             |                |               |                   |                  |

    namelookup:{b0000}        |               |                   |                  |

                        connect:{b0001}       |                   |                  |

                                    pretransfer:{b0002}           |                  |

                                                      starttransfer:{b0003}          |

                                                                                 total:{b0004}

"""[1:]



http_template = """

  DNS Lookup   TCP Connection   Server Processing   Content Transfer

[   {a0000}  |     {a0001}    |      {a0003}      |      {a0004}     ]

             |                |                   |                  |

    namelookup:{b0000}        |                   |                  |

                        connect:{b0001}           |                  |

                                      starttransfer:{b0003}          |

                                                                 total:{b0004}

"""[1:]





\# Color code is copied from https\://github.com/reorx/python-terminal-color/blob/master/color_simple.py

ISATTY = sys.stdout.isatty()





def make_color(code):

    def color_func(s):

        if not ISATTY:

            return s

        tpl = '\x1b[{}m{}\x1b[0m'

        return tpl.format(code, s)

    return color_func





red = make_color(31)

green = make_color(32)

yellow = make_color(33)

blue = make_color(34)

magenta = make_color(35)

cyan = make_color(36)



bold = make_color(1)

underline = make_color(4)



grayscale = {(i - 232): make_color('38;5;' + str(i)) for i in xrange(232, 256)}





def quit(s, code=0):

    if s is not None:

        print(s)

    sys.exit(code)





def print_help():

    help = """

Usage: httpstat URL [CURL_OPTIONS]

       httpstat -h | --help

       httpstat --version



Arguments:

  URL     url to request, could be with or without \`http(s)://\` prefix



Options:

  CURL_OPTIONS  any curl supported options, except for -w -D -o -S -s,

                which are already used internally.

  -h --help     show this screen.

  --version     show version.



Environments:

  HTTPSTAT_SHOW_BODY    Set to \`true\` to show response body in the output,

                        note that body length is limited to 1023 bytes, will be

                        truncated if exceeds. Default is \`false\`.

  HTTPSTAT_SHOW_IP      By default httpstat shows remote and local IP/port address.

                        Set to \`false\` to disable this feature. Default is \`true\`.

  HTTPSTAT_SHOW_SPEED   Set to \`true\` to show download and upload speed.

                        Default is \`false\`.

  HTTPSTAT_SAVE_BODY    By default httpstat stores body in a tmp file,

                        set to \`false\` to disable this feature. Default is \`true\`

  HTTPSTAT_CURL_BIN     Indicate the curl bin path to use. Default is \`curl\`

                        from current shell $PATH.

  HTTPSTAT_DEBUG        Set to \`true\` to see debugging logs. Default is \`false\`

"""[1:-1]

    print(help)





def main():

    filename = '/tmp/domain.log'

    args = sys.argv[1:]

    if not args:

        print_help()

        quit(None, 0)



    # get envs

    show_body = 'true' in ENV_SHOW_BODY.get('false').lower()

    show_ip = 'true' in ENV_SHOW_IP.get('true').lower()

    show_speed = 'true'in ENV_SHOW_SPEED.get('false').lower()

    save_body = 'true' in ENV_SAVE_BODY.get('true').lower()

    curl_bin = ENV_CURL_BIN.get('curl')

    is_debug = 'true' in ENV_DEBUG.get('false').lower()



    # configure logging

    if is_debug:

        log_level = logging.DEBUG

    else:

        log_level = logging.INFO

    logging.basicConfig(level=log_level)

    lg = logging.getLogger('httpstat')



    # log envs

    lg.debug('Envs:\n%s', '\n'.join('  {}={}'.format(i.key, i.get('')) for i in Env.\_instances))

    lg.debug('Flags: %s', dict(

        show_body=show_body,

        show_ip=show_ip,

        show_speed=show_speed,

        save_body=save_body,

        curl_bin=curl_bin,

        is_debug=is_debug,

    ))



    # get url

    url = args[0]

    if url in ['-h', '--help']\:

        print_help()

        quit(None, 0)

    elif url == '--version':

        print('httpstat {}'.format(\_\_version\_\_))

        quit(None, 0)



    curl_args = args[1:]



    # check curl args

    exclude_options = [

        '-w', '--write-out',

        '-D', '--dump-header',

        '-o', '--output',

        '-s', '--silent',

    ]

    for i in exclude_options:

        if i in curl_args:

            quit(yellow('Error: {} is not allowed in extra curl args'.format(i)), 1)



    # tempfile for output

    bodyf = tempfile.NamedTemporaryFile(delete=False)

    bodyf.close()



    headerf = tempfile.NamedTemporaryFile(delete=False)

    headerf.close()



    # run cmd

    cmd_env = os.environ.copy()

    cmd_env.update(

        LC_ALL='C',

    )

    cmd_core = [curl_bin, '-w', curl_format, '-D', headerf.name, '-o', bodyf.name, '-s', '-S']

    cmd = cmd_core + curl_args + [url]

    lg.debug('cmd: %s', cmd)

    p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=cmd_env)

    out, err = p.communicate()

    if PY3:

        out, err = out.decode(), err.decode()

    lg.debug('out: %s', out)



    # print stderr

    if p.returncode == 0:

        if err:

            print(grayscale[16]\(err))

    else:

        \_cmd = list(cmd)

        \_cmd[2] = '\<output-format>'

        \_cmd[4] = '\<tempfile>'

        \_cmd[6] = '\<tempfile>'

        print('> {}'.format(' '.join(\_cmd)))

        quit(yellow('curl error: {}'.format(err)), p.returncode)



    # parse output

    try:

        d = json.loads(out)

    except ValueError as e:

        print(yellow('Could not decode json: {}'.format(e)))

        print('curl result:', p.returncode, grayscale[16]\(out), grayscale[16]\(err))

        quit(None, 1)

    for k in d:

        if k.startswith('time\_'):

            d[k] = int(d[k] \* 1000)



    # calculate ranges

    d.update(

        range_dns=d['time_namelookup'],

        range_connection=d['time_connect'] - d['time_namelookup'],

        range_ssl=d['time_pretransfer'] - d['time_connect'],

        range_server=d['time_starttransfer'] - d['time_pretransfer'],

        range_transfer=d['time_total'] - d['time_starttransfer'],

    )



    # ip

    if show_ip:

        s = 'Connected to {}:{} from {}:{}'.format(

            cyan(d['remote_ip']), cyan(d['remote_port']),

            d['local_ip'], d['local_port'],

        )

        #print(s)

        #print()



    # print header & body summary

    with open(headerf.name, 'r') as f:

        headers = f.read().strip()

    # remove header file

    lg.debug('rm header file %s', headerf.name)

    os.remove(headerf.name)



    for loop, line in enumerate(headers.split('\n')):

        if loop == 0:

            p1, p2 = tuple(line.split('/'))

            #print(green(p1) + grayscale[14]\('/') + cyan(p2))

            res_status = int(p2.split(' ')[1])

            #print(res_status)

        else:

            pos = line.find(':')

            #print(grayscale[14]\(line[:pos + 1]) + cyan(line[pos + 1:]))



    #print()



    # body

    if show_body:

        body_limit = 1024

        with open(bodyf.name, 'r') as f:

            body = f.read().strip()

        body_len = len(body)



        if body_len > body_limit:

            #print(body[:body_limit] + cyan('...'))

            #print()

            s = '{} is truncated ({} out of {})'.format(green('Body'), body_limit, body_len)

            if save_body:

                s += ', stored in: {}'.format(bodyf.name)

            #print(s)

        #else:

            #print(body)

    #else:

        #if save_body:

            #print('{} stored in: {}'.format(green('Body'), bodyf.name))



    # remove body file

    if not save_body:

        lg.debug('rm body file %s', bodyf.name)

        os.remove(bodyf.name)



    # print stat

    if url.startswith('https\://'):

        template = https_template

    else:

        template = http_template



    # colorize template first line

    tpl_parts = template.split('\n')

    tpl_parts[0] = grayscale[16]\(tpl_parts[0])

    template = '\n'.join(tpl_parts)



    def fmta(s):

        return cyan('{:^7}'.format(str(s) + 'ms'))



    def fmtb(s):

        return cyan('{:<7}'.format(str(s) + 'ms'))



    stat = template.format(

        # a

        a0000=fmta(d['range_dns']),

        a0001=fmta(d['range_connection']),

        a0002=fmta(d['range_ssl']),

        a0003=fmta(d['range_server']),

        a0004=fmta(d['range_transfer']),

        # b

        b0000=fmtb(d['time_namelookup']),

        b0001=fmtb(d['time_connect']),

        b0002=fmtb(d['time_pretransfer']),

        b0003=fmtb(d['time_starttransfer']),

        b0004=fmtb(d['time_total']),

    )



    dns_lookup        = int(d['range_dns'])

    tcp_connection    = int(d['range_connection'])

    tls_handshake     = int(d['range_ssl'])

    server_processing = int(d['range_server'])

    content_transfer  = int(d['range_transfer'])

    total_time        = int(d['time_total'])



    print(url, res_status, dns_lookup, tcp_connection, tls_handshake, server_processing, content_transfer, total_time)





    # speed, originally bytes per second

    if show_speed:

        print('speed_download: {:.1f} KiB/s, speed_upload: {:.1f} KiB/s'.format(

            d['speed_download'] / 1024, d['speed_upload'] / 1024))





if \_\_name\_\_ == '\_\_main\_\_':

    main()

```
