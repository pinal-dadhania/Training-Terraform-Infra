
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.80.0"
    }
    null = {
      source = "hashicorp/null"
    }
  }
  required_version = "= 1.13.3"
}

provider "aws" {
  region = "us-west-2"
  alias = "us-west-2"
}
