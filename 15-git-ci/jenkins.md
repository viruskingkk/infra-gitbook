# Jenkins：Controller、Agent、Jenkinsfile 與 AWX

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| AWX | AWX | Ansible 自動化的 Web/API、權限及任務治理平台。 | Job Template、Inventory、Audit。 |
| Pipeline | Pipeline | 工作流水線；依條件執行一系列任務。 | GitLab validate→deploy。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| Helm Chart | Helm chart | Kubernetes 套件模板、預設值與中繼資料的集合。 | helm template 渲染 YAML。 |
| API | Application Programming Interface | 應用程式介面；定義系統間的呼叫方式。 | CLI 或自動化呼叫雲端 API。 |
| Digest | Content digest | 內容雜湊；用來辨識特定 artifact 內容。 | sha256 比可變 tag 更適合固定版本。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


> **學習目標：** Pipeline 編排、可控自動化。本文為通用教學及參考架構；不是特定企業內部文件。Lab 指令需先核對版本、平台及授權範圍。

## 1. 這是什麼？

Jenkins controller 管理排程及配置，agent 執行工作。長期維護需關注 plugin、credential、controller 備份。

## 2. 架構與流程

```mermaid
flowchart LR
  N0["Git"]
  N1["Jenkins Controller"]
  N2["Agent"]
  N3["Build / AWX / Deploy"]
  N0 --> N1
  N1 --> N2
  N2 --> N3
```

箭頭表示概念上的資料或操作流向，不代表固定的實際部署拓撲。

## 3. 安裝與初次操作

使用官方 Jenkins LTS Docker 文件，選固定 LTS 版本、持久 JENKINS_HOME、localhost 8080。初始密碼只在本機讀取，不貼到公開場所。

**完整可複製練習配置：** [開啟 Lab](../19-labs/ci-iac.md)。

### 操作指令／查詢範例

```bash
docker run -d --name jenkins-lab -p 127.0.0.1:8080:8080 -v jenkins_lab_home:/var/jenkins_home jenkins/jenkins:lts-jdk21
docker logs --tail 50 jenkins-lab
```

## 4. 怎麼知道成功？

完成初始安全設定；建立 Pipeline 並使用下方 Jenkinsfile。LTS tag 會變動，正式環境應固定 digest 或確切版本。

## 5. Kubernetes／容器部署方法

使用維護中的 Jenkins Helm chart、Kubernetes plugin ephemeral agents；controller 不執行不可信 build，agent SA 最小權限。

## 6. 維護、調校與排障

固定 plugin 版本、限制 script approval、credential scope、backup restore、agent isolation；AWX API 需追蹤 job id、結果與錯誤。

先確認實際症狀、保存指標及日誌，再變更設定；以調整前後相同負載測量成果。升級前確認版本相容性、備份及回復方式，正式環境不得直接使用 Lab 密碼或公開管理 port。

## 7. 官方文件

- [產品／技術官方文件](https://www.jenkins.io/doc/book/installing/docker/)
- [Linux 主機排查](../01-foundations/linux-diagnostics.md)
- [事故應變](../04-reliability/incident-response.md)
