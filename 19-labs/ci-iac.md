# CI/CD 與 IaC 可複製 Lab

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
