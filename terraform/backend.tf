terraform {
  backend "s3" {
    bucket       = "techfest-tfstate-fatima-2026"
    key          = "techfest/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}