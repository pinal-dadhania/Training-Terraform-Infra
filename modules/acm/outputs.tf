output "certificate_arn" {
  value = aws_acm_certificate.acm_certificate[0].arn
  description = "ARN of the ACM certificate."
}

output "dns_validation_records" {
  value = aws_acm_certificate.acm_certificate[0].dns_validation_records
  description = "DNS validation records for the ACM certificate."
}