terraform {
  backend "s3" {
    bucket       = "myapp-tfstate-539247450175-eu-west-1"
    key          = "user-app/prod/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
