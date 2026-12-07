output "public_subnet_ids" {
  value = module.vpc_dev.public_subnet_ids
}

output "vpc_id" {
  value = module.vpc_dev.vpc_id
}

output "public_subnet_azs" {
  value = module.vpc_dev.public_subnet_azs
}

