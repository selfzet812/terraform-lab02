module "vpc_dev" {
  source         = "../modules/vpc"
  name           = var.name
  cidr           = var.cidr
  public_subnets = var.public_subnets
}