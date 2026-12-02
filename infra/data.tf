data "aws_caller_identity" "current" {}
data "aws_availability_zones" "available" { state = "available" }
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}
locals {
  name          = var.name
  ami           = coalesce(var.ami_id, nonsensitive(data.aws_ssm_parameter.al2023.value))
  services      = toset(["frontend", "time", "profile"])
  jenkins_https = var.domain_name != null
  app_https     = var.app_domain != null
  domains       = { for k, v in { jenkins = var.domain_name, app = var.app_domain } : k => v if v != null }
}
check "configuration" {
  assert {
    condition     = length(local.domains) == 0 || var.zone_id != null
    error_message = "Provide zone_id for custom domain names."
  }
}
