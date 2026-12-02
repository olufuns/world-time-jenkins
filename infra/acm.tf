resource "aws_acm_certificate" "cert" {
  for_each          = local.domains
  domain_name       = each.value
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
    precondition {
      condition     = var.zone_id != null
      error_message = "Custom DNS requires an owned, public Route 53 hosted zone ID."
    }
  }
}
resource "aws_route53_record" "validation" {
  for_each = local.domains
  zone_id  = var.zone_id
  name     = one(aws_acm_certificate.cert[each.key].domain_validation_options).resource_record_name
  type     = one(aws_acm_certificate.cert[each.key].domain_validation_options).resource_record_type
  records  = [one(aws_acm_certificate.cert[each.key].domain_validation_options).resource_record_value]
  ttl      = 60
}
resource "aws_acm_certificate_validation" "cert" {
  for_each                = local.domains
  certificate_arn         = aws_acm_certificate.cert[each.key].arn
  validation_record_fqdns = [aws_route53_record.validation[each.key].fqdn]
}
