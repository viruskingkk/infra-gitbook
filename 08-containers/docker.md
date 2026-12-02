# Docker 基礎、Image、Container、Volume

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
