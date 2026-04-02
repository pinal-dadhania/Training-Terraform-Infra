output "public_alb_dns" {
  value = aws_lb.public_alb.dns_name
}
output "public_alb_arn" {
  value = aws_lb.public_alb.arn
}
output "public_alb_security_groups" {
  value = aws_lb.public_alb.security_groups
}
output "internal_alb_dns" {
  value = aws_lb.internal_alb.dns_name
}
output "internal_alb_arn" {
  value = aws_lb.internal_alb.arn
}
output "internal_alb_security_groups" {
  value = aws_lb.internal_alb.security_groups
}
output "nginx_tg_arn" {
  value = aws_lb_target_group.nginx_tg.arn
}
output "nginx_tg_name" {
  value = aws_lb_target_group.nginx_tg.name
}
output "nginx_tg_id" {
  value = aws_lb_target_group.nginx_tg.id
}
output "nodejs_app_tg_arn" {
  value = aws_lb_target_group.nodejs_app_tg.arn
}
output "nodejs_app_tg_name" {
  value = aws_lb_target_group.nodejs_app_tg.name
}
output "nodejs_app_tg_id" {
  value = aws_lb_target_group.nodejs_app_tg.id
}
output "alb_listener_arn" {
  value = aws_lb_listener.alb_public_listener.arn
}
output "alb_listener_id" {
  value = aws_lb_listener.alb_public_listener.id
}
