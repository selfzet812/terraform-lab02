terraform {
  backend "s3" {
    bucket       = "unckle-tf-lab-01"
    region       = "eu-central-1"
    key          = "app/terraform.tfstate"
    use_lockfile = true
    encrypt      = true
    profile      = "default"
  }
}