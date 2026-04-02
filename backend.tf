terraform {
  backend "s3" {
    bucket = "bucket-name"
    key = "terraform.tfstate"
    region = "us-west-2"

     use_lockfile = true
  #  dynamodb_table = "terraform-state-lock"
    encrypt = true

    workspace_key_prefix = "terraform"
  }
}