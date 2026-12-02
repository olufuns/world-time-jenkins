# Jenkins NLB is optional. SSM port forwarding is the default.
resource "aws_lb" "jenkins_app_nlb" {
  count                            = local.jenkins_https ? 1 : 0
  name                             = "${local.name}-jenkins-nlb"
  internal                         = false
  load_balancer_type               = "network"
  subnets                          = aws_subnet.public[*].id
  security_groups                  = [aws_security_group.nlb[0].id]
  enable_cross_zone_load_balancing = true
}
resource "aws_lb_target_group" "jenkins_controller_tg" {
  count    = local.jenkins_https ? 1 : 0
  name     = "${local.name}-jenkins-tg"
  port     = 8080
  protocol = "TCP"
  vpc_id   = aws_vpc.main.id
  health_check { protocol = "TCP" }
}
resource "aws_lb_target_group_attachment" "controller_attachment" {
  count            = local.jenkins_https ? 1 : 0
  target_group_arn = aws_lb_target_group.jenkins_controller_tg[0].arn
  target_id        = aws_instance.jenkins_app_controller.id
  port             = 8080
}
resource "aws_lb_listener" "jenkins_controller_listener" {
  count             = local.jenkins_https ? 1 : 0
  load_balancer_arn = aws_lb.jenkins_app_nlb[0].arn
  port              = 443
  protocol          = "TLS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate_validation.cert["jenkins"].certificate_arn
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.jenkins_controller_tg[0].arn
  }
}
# Separate public ALB for the application, routing by HTTP path.
resource "aws_lb" "app" {
  name                       = "${local.name}-app-alb"
  internal                   = false
  load_balancer_type         = "application"
  subnets                    = aws_subnet.public[*].id
  security_groups            = [aws_security_group.alb.id]
  drop_invalid_header_fields = true
}
resource "aws_lb_target_group" "app" {
  for_each             = local.services
  name                 = "${local.name}-${each.key}-tg"
  port                 = 8080
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = aws_vpc.main.id
  deregistration_delay = 30
  health_check {
    path                = "/health"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}
resource "aws_lb_listener" "app_http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = local.app_https ? "redirect" : "forward"
    target_group_arn = local.app_https ? null : aws_lb_target_group.app["frontend"].arn
    dynamic "redirect" {
      for_each = local.app_https ? [1] : []
      content {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }
}
resource "aws_lb_listener" "app_https" {
  count             = local.app_https ? 1 : 0
  load_balancer_arn = aws_lb.app.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate_validation.cert["app"].certificate_arn
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app["frontend"].arn
  }
}
resource "aws_lb_listener_rule" "api" {
  for_each     = { time = 10, profile = 20 }
  listener_arn = local.app_https ? aws_lb_listener.app_https[0].arn : aws_lb_listener.app_http.arn
  priority     = each.value
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app[each.key].arn
  }
  condition {
    path_pattern { values = ["/api/${each.key}", "/api/${each.key}/*"] }
  }
}
