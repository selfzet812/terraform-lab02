###  DJANGO
output "django_public_ip" {
  value = aws_instance.django.public_ip
}
output "django_private_ip" {
  value = aws_instance.django.private_ip
}
output "django_instance_id" {
  value = aws_instance.django.id
}

###  POSTGRES
output "postgres_public_ip" {
  value = aws_instance.postgres.public_ip
}
output "postgres_private_ip" {
  value = aws_instance.postgres.private_ip
}
output "postgres_instance_id" {
  value = aws_instance.postgres.id
}

output "postgres_ebs_volume_id" {
  value = aws_ebs_volume.postgres_data.id
}
output "postgres_ebs_az" {
  value = aws_ebs_volume.postgres_data.availability_zone
}
output "postgres_ebs_volume_device_name" {
  value = aws_volume_attachment.postgres.device_name
}



### SECURITY GROUPS

output "django_security_group" {
  value = aws_security_group.django.id
}

output "postgres_security_group" {
  value = aws_security_group.postgres.id
}


###  IAM

output "ec2_iam_role_arn" {
  value = aws_iam_role.instance.arn
}

output "ec2_iam_instance_profile_name" {
  value = aws_iam_instance_profile.ec2.name
}