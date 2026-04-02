#---------------------------------------AWS Route 53---------------------------------------

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  name = var.domain_name
}

# Create a Route 53 Record Set for the CloudFront distribution
resource "aws_route53_record" "cloudfront" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"
  alias {
    name = var.cloudfront_domain_name
    zone_id = var.cloudfront_zone_id
    evaluate_target_health = false
  }
  ttl     = 300
  records = [var.cloudfront_domain_name]
}
