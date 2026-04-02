data "aws_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

#------------------------------Bastion SG---------------------------------

resource "aws_security_group" "bastion_sg" {
  name        = "bastion-sg"
  description = "Security group for bastion host"
  vpc_id      = var.vpc_id

  ingress {
    description      = "Allow SSH from anywhere"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    }

  egress {
    description      = "Allow all outbound traffic"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    }

  tags = {
    Name = "bastion-sg"
    Environment = var.environment
    }
}

#------------------------------ALB SG---------------------------------

resource "aws_security_group" "public_alb_sg" {
  name        = "${var.environment}-public-alb-sg"
  description = "Allow HTTP/HTTPS from Internet"
  vpc_id      = var.vpc_id

  ingress {
    description      = "Allow HTTP from anywhere"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    prefix_list_ids = [
        data.aws_prefix_list.cloudfront.id
      ]
    }

  ingress {
    description      = "Allow HTTPS from anywhere"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    prefix_list_ids = [
      data.aws_prefix_list.cloudfront.id
    ]
  }

  egress {
    description      = "Allow all outbound traffic"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    }

    tags = {
        Name = "${var.environment}-public-alb-sg"
        Environment = var.environment
        }
}

# resource "aws_security_group" "internal_alb_sg" {
#   name        = "${var.environment}-internal-alb-sg"
#   description = "Allow HTTP from public ALB SG"
#   vpc_id      = var.vpc_id

#   ingress {
#     description      = "Allow HTTP from public ALB SG"
#     from_port        = 80
#     to_port          = 80
#     protocol         = "tcp"
#     security_groups  = [aws_security_group.public_alb_sg.id]
#     }

#   egress {
#     description      = "Allow all outbound traffic"
#     from_port        = 0
#     to_port          = 0
#     protocol         = "-1"
#     cidr_blocks      = ["0.0.0.0/0"]
#     } 

#     tags = {
#     Name        = "${var.environment}-internal-alb-sg"
#     Environment = var.environment
#   }
# }

# #------------------------------ECS SG---------------------------------

# resource "aws_security_group" "ecs_sg" {
#   name        = "ecs-sg"
#   description = "Security group for ECS tasks"
#   vpc_id      = var.vpc_id

#   ingress {
#     description      = "Allow HTTP from ALB SG"
#     from_port        = 80
#     to_port          = 80
#     protocol         = "tcp"
#     security_groups  = [aws_security_group.alb_sg.id]
#     }

#   egress {
#     description      = "Allow all outbound traffic"
#     from_port        = 0
#     to_port          = 0
#     protocol         = "-1"
#     cidr_blocks      = ["0.0.0.0/0"]
#     }

#     tags = {
#       Name = "ecs-sg"
#     }
# }

#------------------------------Nginx SG---------------------------------

# resource "aws_security_group" "nginx_sg" {
#   name        = "${var.environment}-nginx-sg"
#   description = "Allow traffic from Public ALB"
#   vpc_id      = var.vpc_id

#   ingress {
#     description     = "Allow HTTP from Public ALB"
#     from_port       = 80
#     to_port         = 80
#     protocol        = "tcp"
#     security_groups = [aws_security_group.public_alb_sg.id]
#   }

#   egress {
#     description = "Allow outbound to internal ALB"
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = {
#     Name = "${var.environment}-nginx-sg"
#   }
# }

#------------------------------Nginx SG---------------------------------

# resource "aws_security_group" "nginx_sg" {
#   name        = "${var.environment}-nginx-sg"
#   description = "Allow traffic from Public ALB"
#   vpc_id      = var.vpc_id

#   ingress {
#     description     = "Allow HTTP from Public ALB"
#     from_port       = 80
#     to_port         = 80
#     protocol        = "tcp"
#     security_groups = [aws_security_group.public_alb_sg.id]
#   }

#   egress {
#     description = "Allow outbound to internal ALB"
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = {
#     Name = "${var.environment}-nginx-sg"
#   }
# }

#------------------------------Nodejs SG---------------------------------

resource "aws_security_group" "nodejs_app_sg" {
  name        = "${var.environment}-nodejs-app-sg"
  description = "Allow traffic from ALB to ECS NodeJS containers"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow NodeJS traffic from ALB"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.public_alb_sg.id]
  }

  egress {
    description = "Allow outbound internet traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment}-nodejs-app-sg"
  }
}

#------------------------------RDS SG---------------------------------

resource "aws_security_group" "rds_sg" {
  name        = "rds-sg"
  description = "Security group for RDS instance"
  vpc_id      = var.vpc_id

  ingress {
    description      = "Allow MySQL from nodejs app SG"
    from_port        = 3306
    to_port          = 3306
    protocol         = "tcp"
    security_groups  = [aws_security_group.nodejs_app_sg.id]
    }

  tags = {
    Name = "rds-sg"
  }
}