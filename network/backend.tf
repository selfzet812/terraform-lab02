terraform {
  backend "s3" {
    bucket       = "unckle-tf-lab-01"
    region       = "eu-central-1"
    key          = "network/terraform.tfstate"
    use_lockfile = true
    encrypt      = true
  }
}