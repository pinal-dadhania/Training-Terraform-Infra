resource "aws_ecr_repository" "ecr_repos" {
  for_each = toset(var.repository_names)
  name = each.value
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
   Name = each.value
  }
  
}

resource "aws_ecr_lifecycle_policy" "lifecycle" {
  repository = each.value.name
  for_each = aws_ecr_repository.ecr_repos

  policy     = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images and expire the rest"
        selection    = {
          tagStatus    = "any"
          countType    = "imageCountMoreThan"
          countNumber  = 10
        }
        action       = {
          type = "expire"
        }
      }
    ]
  })
}