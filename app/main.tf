module "app" {
  source            = "../modules/app"
  vpc_id            = data.terraform_remote_state.network.outputs.vpc_id
  subnet_id         = data.terraform_remote_state.network.outputs.public_subnet_ids[0]
  subnet_az         = data.terraform_remote_state.network.outputs.public_subnet_azs[0]
  admin_ip_cidr     = var.admin_ip_cidr
  key_name          = var.key_name
  instance_type     = var.instance_type
  postgres_ebs_size = var.postgres_ebs_size
}