resource "aws_route53_record" "jenkins_app_route53" {
  count   = local.jenkins_https ? 1 : 0
  zone_id = var.zone_id
  name    = var.domain_name
  type    = "A"
  alias {
    name                   = aws_lb.jenkins_app_nlb[0].dns_name
    zone_id                = aws_lb.jenkins_app_nlb[0].zone_id
    evaluate_target_health = true
  }
}
resource "aws_route53_record" "app" {
  count   = local.app_https ? 1 : 0
  zone_id = var.zone_id
  name    = var.app_domain
  type    = "A"
  alias {
    name                   = aws_lb.app.dns_name
    zone_id                = aws_lb.app.zone_id
    evaluate_target_health = true
  }
}
