# 新人學習地圖：DevOps、SRE、OPS、Infra

> **學習目標：** 四種角色的差異、共同能力與學習順序。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

DevOps 讓軟體能持續交付；SRE 用工程方法提升可靠性；OPS 負責服務營運及例行維護；Infra 負責運算、網路、儲存及基礎平台。先學會定位問題，再學自動化。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["新人"]
  N1["Linux / Network"]
  N2["Docker"]
  N3["Kubernetes"]
  N4["CI/CD"]
  N5["Observability"]
  N6["SRE"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
  N3 --> N4
  N4 --> N5
  N5 --> N6
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

在個人 VM 練習帳號、權限、systemd、DNS 與 HTTP，再用 Docker Compose 建立一個 Web + DB Lab。用 Git 記錄每次設定變更。

### 操作指令／查詢範例

```bash
whoami
ip route
ss -lnt
curl -I https://example.com
```

## 4. 怎麼知道成功？

能說明 DNS、TCP、HTTP、Process、Filesystem 的關係；能從服務異常找到日誌並提出驗證方法。

## 5. Kubernetes／容器部署方法

在隔離 Lab 使用 kind 或 minikube，再練習 Deployment、Service、PVC 與 rollout。不要在正式環境練習。

## 6. 維護、調校與排障

每日記錄症狀、證據、處置、結果。每週完成一次還原或故障演練；以可重現結果取代背誦指令。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://kubernetes.io/docs/tutorials/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
