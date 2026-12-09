###  DJANGO
output "django_public_ip" {
  value = module.app.django_public_ip
}
output "django_private_ip" {
  value = module.app.django_private_ip
}
output "django_instance_id" {
  value = module.app.django_instance_id
}

###  POSTGRES
output "postgres_public_ip" {
  value = module.app.postgres_public_ip
}
output "postgres_private_ip" {
  value = module.app.postgres_private_ip
}
output "postgres_instance_id" {
  value = module.app.postgres_instance_id
}

output "postgres_ebs_volume_id" {
  value = module.app.postgres_ebs_volume_id
}
output "postgres_ebs_az" {
  value = module.app.postgres_ebs_az
}
output "postgres_ebs_volume_device_name" {
  value = module.app.postgres_ebs_volume_device_name
}



### SECURITY GROUPS

output "django_security_group" {
  value = module.app.django_security_group
}

output "postgres_security_group" {
  value = module.app.postgres_security_group
}


###  IAM

output "ec2_iam_role_arn" {
  value = module.app.ec2_iam_role_arn
}

output "ec2_iam_instance_profile_name" {
  value = module.app.ec2_iam_instance_profile_name
}