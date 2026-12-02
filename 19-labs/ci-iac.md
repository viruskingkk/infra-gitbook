# CI/CD 與 IaC 可複製 Lab

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| CI | Continuous Integration | 持續整合；頻繁整合及自動驗證變更。 | lint、test、build。 |
| CD | Continuous Delivery / Continuous Deployment | 持續交付／持續部署；將已驗證變更送往可發布狀態或自動上線。 | 是否需要人工核准視制度。 |
| CI/CD | Continuous Integration / Continuous Delivery or Deployment | 持續整合及交付／部署的工程流程。 | 測試、建置、核准、發布、驗證。 |
| IaC | Infrastructure as Code | 基礎架構即程式碼；以可版本化配置管理基礎設施。 | Terraform module、Ansible playbook。 |
| Git | Git | 分散式版本控制系統。 | 保存程式及配置變更歷史。 |
| Commit | Commit | 版本控制中的變更快照紀錄。 | 可追蹤某次配置更新。 |
| Pipeline | Pipeline | 工作流水線；依條件執行一系列任務。 | GitLab validate→deploy。 |
| Artifact | Artifact | 工作產出；可保存的建置或測試結果。 | image、報告或二進位檔案。 |
| Playbook | Ansible playbook | 以 YAML 定義自動化任務的檔案。 | 主機巡檢。 |
| Audit | Audit | 稽核；記錄並查核誰在何時做了什麼。 | 審核正式環境部署紀錄。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


所有範例只做文字輸出、Git 檢查或本機資源，不會部署雲端或正式服務。請分別放入各工具指定的檔案名稱，勿混用。

## GitHub Actions — .github/workflows/ci.yml

```yaml
name: handbook-ci
on: [push, pull_request]
permissions:
  contents: read
jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: git diff --check
      - run: echo "CI lab passed"

```

## GitLab CI — .gitlab-ci.yml

```yaml
stages: [validate, test]
validate:
  stage: validate
  image: alpine:3.20
  script:
    - test -f README.md
test:
  stage: test
  image: alpine:3.20
  script:
    - echo "CI lab passed"

```

## Drone — .drone.yml

```yaml
kind: pipeline
type: docker
name: handbook
steps:
  - name: validate
    image: alpine:3.20
    commands:
      - test -f README.md
      - echo "CI lab passed"

```

## Jenkins — Jenkinsfile

```groovy
pipeline {
  agent any
  stages {
    stage('Validate') {
      steps {
        echo 'CI lab passed'
      }
    }
  }
}

```

Jenkins Lab 需有受控 agent；正式不讓不可信 job 任意使用 controller。

## Terraform — main.tf（本機資源）

```hcl
terraform {
  required_version = ">= 1.4"
}
resource "terraform_data" "demo" {
  input = "handbook-lab"
}
output "demo" {
  value = terraform_data.demo.output
}

```
```bash
terraform init
terraform fmt -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output
```

## Ansible — playbook.yml（唯讀）

```yaml
- name: Local health check
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: Read uptime
      ansible.builtin.command: uptime
      changed_when: false

```
```bash
ansible-playbook -i localhost, --syntax-check playbook.yml
ansible-playbook -i localhost, playbook.yml
```

## 驗收與正式化

確認正常流程成功、測試失敗可阻止後續 job。正式流程再加入 immutable artifact、掃描、核准、環境身份、Smoke Test、回滾及 audit。GitHub action 版本在正式使用時應 pin 至核准 commit SHA；示例 tag 需核對安全更新。以上尚未在本次工作實際執行 pipeline。
