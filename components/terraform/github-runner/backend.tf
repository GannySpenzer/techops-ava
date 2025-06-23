terraform {
  required_version = ">= 1.12.2"

  backend "s3" {
    region         = "us-east-1"
    bucket         = "oprx-gbl-root-tfstate"
    key            = "terraform.tfstate"
    dynamodb_table = "oprx-gbl-root-tfstate-lock"
    profile        = ""
    assume_role = {
      role_arn       = "arn:aws:iam::503706709474:role/CICD"
    }
    encrypt        = true
  }
}
