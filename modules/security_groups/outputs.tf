output "bastion_sg_id" {
  value = aws_security_group.bastion_sg.id
}

output "alb_sg_id" {
  value = aws_security_group.public_alb_sg.id
}

output "internal_alb_sg_id" {
  value = aws_security_group.internal_alb_sg.id
}


output "ecs_sg_id" {
  value = aws_security_group.ecs_sg.id
}   

output "rds_sg_id" {
  value = aws_security_group.rds_sg.id
}   
