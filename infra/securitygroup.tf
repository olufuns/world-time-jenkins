resource "aws_security_group" "controller" {
  name        = "${local.name}-controller-sg"
  description = "Jenkins controller; SSM or restricted NLB only"
  vpc_id      = aws_vpc.main.id
}
resource "aws_security_group" "agent" {
  name        = "${local.name}-agent-sg"
  description = "SSH only from Jenkins controller"
  vpc_id      = aws_vpc.main.id
}
resource "aws_security_group" "nlb" {
  count  = local.jenkins_https ? 1 : 0
  name   = "${local.name}-jenkins-nlb-sg"
  vpc_id = aws_vpc.main.id
}
resource "aws_security_group" "alb" {
  name   = "${local.name}-app-alb-sg"
  vpc_id = aws_vpc.main.id
}
resource "aws_security_group" "tasks" {
  name   = "${local.name}-tasks-sg"
  vpc_id = aws_vpc.main.id
}
resource "aws_vpc_security_group_egress_rule" "out" {
  for_each          = merge({ controller = aws_security_group.controller.id, agent = aws_security_group.agent.id, alb = aws_security_group.alb.id, tasks = aws_security_group.tasks.id }, local.jenkins_https ? { nlb = aws_security_group.nlb[0].id } : {})
  security_group_id = each.value
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
resource "aws_vpc_security_group_ingress_rule" "agent_ssh" {
  security_group_id            = aws_security_group.agent.id
  referenced_security_group_id = aws_security_group.controller.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}
resource "aws_vpc_security_group_ingress_rule" "nlb_tls" {
  count             = local.jenkins_https ? 1 : 0
  security_group_id = aws_security_group.nlb[0].id
  cidr_ipv4         = var.admin_cidr
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  lifecycle {
    precondition {
      condition     = var.admin_cidr != null
      error_message = "Set admin_cidr before enabling public Jenkins HTTPS."
    }
  }
}
resource "aws_vpc_security_group_ingress_rule" "controller_http" {
  count                        = local.jenkins_https ? 1 : 0
  security_group_id            = aws_security_group.controller.id
  referenced_security_group_id = aws_security_group.nlb[0].id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
}
resource "aws_vpc_security_group_ingress_rule" "app_http" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}
resource "aws_vpc_security_group_ingress_rule" "app_https" {
  count             = local.app_https ? 1 : 0
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
resource "aws_vpc_security_group_ingress_rule" "task_http" {
  security_group_id            = aws_security_group.tasks.id
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
}
