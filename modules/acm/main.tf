resource "aws_acm_certificate" "acm_certificate" {
  count                     = var.enable ? 1 : 0
  domain_name               = var.domain_name
  subject_alternative_names = var.alternative_names
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  
}