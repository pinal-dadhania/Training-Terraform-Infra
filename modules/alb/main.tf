#---------------------------------------Public ALB---------------------------------------#
resource "aws_lb" "public_alb" {
  name               = "${var.environment}-public-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups    = [var.public_alb_sg_id]
  subnets            = var.public_subnet_ids

  tags = {
    Name        = "${var.name}-public-alb"
    Environment = var.environment
  }
}

#----------------------------------------Internal ALB---------------------------------------#
# resource "aws_lb" "internal_alb" {

#   name = "${var.environment}-internal-alb"
#   internal = true
#   load_balancer_type = "application"

#   security_groups = [
#     var.internal_alb_sg_id
#   ]

#   subnets = var.private_subnets_ids 

#   tags = {
#     Name = "${var.environment}-internal-alb"
#     Environment = var.environment
#   }
# }

#----------------------------------------ALB Target Group for Nginx---------------------------------------#
# resource "aws_lb_target_group" "nginx_tg" {
#   name     = "${var.environment}-nginx-tg"
#   port     = 80
#   protocol = "HTTP"
#   vpc_id   = var.vpc_id
#   target_type = "ip"

#   health_check {
#     path                = "/"
#     protocol            = "HTTP"
#     matcher             = "200-399"
#     interval            = 30
#     timeout             = 5
#     healthy_threshold   = 3
#     unhealthy_threshold = 3
#   }

#   stickiness {
#     type            = "lb_cookie"
#     enabled         = true
#     cookie_duration = 86400
#   }

#   tags = {
#     Name        = "${var.name}-nginx-tg"
#     Environment = var.environment
#   }
# }

#----------------------------------------ALB Target Group for Node.js App---------------------------------------#
resource "aws_lb_target_group" "nodejs_app_tg" {
  name     = "${var.environment}-nodejs-app-tg"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  target_type = "ip"

  health_check {
    path                = "/api/health"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "${var.name}-nodejs-app-tg"
    Environment = var.environment
  }
}

#----------------------------------------ALB Listener---------------------------------------#
resource "aws_lb_listener" "alb_public_listener" {
  load_balancer_arn = aws_lb.public_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "https_listener" {
  load_balancer_arn = aws_lb.public_alb.arn
  port = 443
  protocol = "HTTPS"
  ssl_policy = "ELBSecurityPolicy-2016-08"
  certificate_arn = var.acm_certificate_arn

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.nodejs_app_tg.arn
  }
}



#----------------------------------------ALB Path based routing---------------------------------------#
resource "aws_lb_listener_rule" "nodejs_app_listener" {
  listener_arn = aws_lb_listener.alb_listener.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.nodejs_app_tg.arn
  }

  condition {
    path_pattern {
      values = ["/api/*"]
    }
  }
}