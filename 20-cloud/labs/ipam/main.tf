terraform {
  required_version = ">= 1.4"
}

locals {
  # 假想位址，實際使用前需由企業 IPAM 核准。
  cloud_cidrs = {
    aws     = "10.10.0.0/16"
    gcp     = "10.20.0.0/16"
    azure   = "10.30.0.0/16"
    alibaba = "10.40.0.0/16"
    tencent = "10.50.0.0/16"
    huawei  = "10.60.0.0/16"
  }
  subnet_numbers = {
    ingress_a = 0
    ingress_b = 1
    app_a     = 10
    app_b     = 11
    data_a    = 20
    data_b    = 21
  }
  network_plan = {
    for cloud, cidr in local.cloud_cidrs : cloud => {
      parent = cidr
      subnets = {
        for name, number in local.subnet_numbers :
        name => cidrsubnet(cidr, 8, number)
      }
    }
  }
}

output "network_plan" {
  value = local.network_plan
}
