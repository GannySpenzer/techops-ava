terraform {
  required_version = ">= 1.0.0"

  backend "s3" {
    region       = "us-east-1"
    bucket       = "oprx-gbl-root-tfstate"
    key          = "terraform.tfstate"
    profile      = ""
    encrypt      = true
    use_lockfile = true

    assume_role = {
      role_arn = "arn:aws:iam::503706709474:role/CICD"
    }
  }
}

