# CloudFront Origin Access Control for S3

resource "aws_cloudfront_origin_access_control" "s3_oac" {
  name                              = "s3-oac-static-site"
  description                       = "OAC for S3 static content"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}



#---------------------------------CloudFront Distribution---------------------------------
resource "aws_cloudfront_distribution" "cdn" {
  enabled = true
  is_ipv6_enabled = true
  comment = "CloudFront distribution for ${var.environment} environment, static + API content"
  default_root_object = "index.html"

  origin {
    domain_name = var.s3_bucket
    origin_id = "s3-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_oac.id
  }

  # ALB Origin (API Requests)

    origin {
    domain_name = var.alb_dns_name
    origin_id   = "alb-origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "s3-origin"

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    compress = true
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

# API Behavior → ALB
  ordered_cache_behavior {
    path_pattern     = "/api/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "alb-origin"

    forwarded_values {
      query_string = true

      cookies {
        forward = "all"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    compress = true
    min_ttl                = 0
    default_ttl            = 0
    max_ttl                = 0
  }

  ## Price Class
  price_class = "PriceClass_100"

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
    acm_certificate_arn = var.acm_certificate_arn
    ssl_support_method = "sni-only"
  }

    dynamic "logging_config" {
    for_each = var.enable_logging ? [1] : []
    content {

      bucket = var.logging_bucket

      include_cookies = false
      prefix          = "cloudfront/"
    }
  }
}