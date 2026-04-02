output "zone_id" {
  value = aws_route53_record.cloudfront.zone_id
}

output "record_name" {
  value = aws_route53_record.cloudfront.name
}

output "record_type" {
  value = aws_route53_record.cloudfront.type
}
output "record_alias" {
  value = aws_route53_record.cloudfront.alias
}

output "name_servers" {
  value = aws_route53_zone.main.name_servers
}