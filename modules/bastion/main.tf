#------------------------------Get Linux AMI ---------------------------------

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners = [ "amazon" ]

  filter {
    name = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name = "virtualization-type"
    values = [ "hvm" ]
  }
}

#------------------------------Bastion EC2 Instance ---------------------------------

resource "aws_instance" "bastion" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.bastion_instance_type

  subnet_id     = var.public_subnet_id
  vpc_security_group_ids = [var.bastion_security_group_id]
  associate_public_ip_address = true

  iam_instance_profile = aws_iam_role.bastion_ssm_role.name
  
  key_name      = var.key_pair_name
  
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted = true
  
  }

  tags = {
    Name = "${var.environment}-bastion"
    Environment = var.environment
  }
}

#------------------------------IAM Role For SSM ---------------------------------

resource "aws_iam_role" "bastion_ssm_role" {
  name = "bastion-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "bastion_ssm_policy_attachment" {
  role       = aws_iam_role.bastion_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

