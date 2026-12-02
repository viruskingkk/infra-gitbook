# Docker 基礎、Image、Container、Volume

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Image | Container image | 容器映像；包含應用與執行環境的封裝模板。 | 用 digest 確認部署版本。 |
| Container | Container | 隔離的執行程序環境，通常共用 host kernel。 | 不等同完整 VM。 |
| Dockerfile | Dockerfile | 定義容器映像建置步驟的文字檔。 | FROM、COPY、RUN。 |
| Pod | Pod | Kubernetes 最小調度單位，可含一個或多個容器。 | 同 Pod 容器共享網路 namespace。 |
| Secret | Secret | Kubernetes 儲存敏感資料的資源；Base64 不是加密。 | 須搭配 RBAC、加密及輪替。 |
| Digest | Content digest | 內容雜湊；用來辨識特定 artifact 內容。 | sha256 比可變 tag 更適合固定版本。 |
| Deployment | Deployment | 管理無狀態應用副本及滾動更新的 Kubernetes 資源。 | 兩個 Web Pod。 |
| CPU | Central Processing Unit | 中央處理器；執行程式指令。 | 高 CPU 需找出實際程序。 |
| Kernel | Kernel | 作業系統核心；管理 CPU、記憶體、裝置及網路。 | sysctl 調整部分核心參數，需先驗證。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** 容器化與可重現環境。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Image 是唯讀模板；Container 是執行中的隔離程序；Volume 保存持久化資料。Container 共用 host kernel。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Dockerfile"]
  N1["Image"]
  N2["Container"]
  N3["Volume"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

依官方文件安裝 Docker Engine 與 Compose plugin，確認版本。選擇官方維護的 nginx 版本做本機 Lab。

### 操作指令／查詢範例

```bash
docker version
docker compose version
docker run --name demo-web -d -p 127.0.0.1:8080:80 nginx:1.28-alpine
curl -I http://127.0.0.1:8080
docker logs --tail 30 demo-web
docker stop demo-web
docker rm demo-web
```

## 4. 怎麼知道成功？

HTTP 回應正常；確認停止容器與刪除資料 volume 的差異。範例 tag 非最新，使用前核對維護狀態。

## 5. Kubernetes／容器部署方法

Kubernetes 使用 image、Pod、Deployment；不要把 Docker socket 掛載到不可信 Pod。

## 6. 維護、調校與排障

設定資源、非 root 使用者、read-only rootfs（依相容性）、log rotation；禁止把 secret 寫進 Dockerfile。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://docs.docker.com/get-started/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)

## 完整實戰：自己建立 Image、限制資源及排障

Docker Engine 管理 image、network、volume 與 container；Dockerfile 是建置指令，Compose 描述多服務。請先依 [官方安裝](https://docs.docker.com/engine/install/) 選 OS 支援方式。Docker group 或 socket 權限通常接近 root，不能任意授予新人。

### 建立第一個自訂 Web Image

在獨立空白目錄建立 Dockerfile 與 index.html：

```dockerfile
FROM nginx:1.28-alpine
COPY index.html /usr/share/nginx/html/index.html
```

```html
<!doctype html>
<html lang="zh-Hant"><meta charset="utf-8">
<title>Handbook Lab</title><h1>Docker Lab OK</h1></html>
```

```bash
docker build -t handbook-web:lab .
docker run -d --name handbook-web-lab \
  --memory 128m --cpus 0.5 \
  -p 127.0.0.1:8080:80 handbook-web:lab
curl -fsS http://127.0.0.1:8080/
docker stats --no-stream handbook-web-lab
docker inspect --format '{{.State.Status}} {{.State.OOMKilled}}' handbook-web-lab
docker logs --tail 30 handbook-web-lab
```

預期頁面顯示 Docker Lab OK。Image tag 為示例系列，正式應固定審核過的 digest。Nginx 例子使用預設 image 使用者，正式需選擇支援 non-root 的 image 並驗證，不直接強制 user 導致服務失敗。

| 問題 | 排查 | 注意 |
|---|---|---|
| 容器 exited | docker ps -a / inspect / logs | 檢查 ExitCode、OOMKilled |
| Port 已占用 | ss -lnt / docker ps | 不任意終止其他服務 |
| 容器間無法連線 | docker network inspect | 容器 localhost 指自己 |
| Volume 沒資料 | docker inspect mounts | bind mount 路徑、owner、volume |
| 磁碟滿 | docker system df | 不直接 system prune -a --volumes |

### 設定與維護

使用 log rotation，控制 image/volume 生命週期，依實際環境設定 healthcheck、memory/CPU、只讀 mount、最小 capability。容器 restart policy 不能替代健康檢查或應用重試。將 secret 移出 Dockerfile、build args 及 Git，避免用 inspect 完整輸出公開憑證。

```bash
docker stop handbook-web-lab
docker rm handbook-web-lab
# 如確定無其他用途，再清除本 Lab 的 image
docker image rm handbook-web:lab
```

僅刪除本練習的具名資源。未在本次工作啟動容器；以上是預期輸出。延伸：[Compose](compose.md)、[Kubernetes](kubernetes.md)。
