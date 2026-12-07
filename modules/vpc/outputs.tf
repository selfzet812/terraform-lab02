output "vpc_id" {
  value = aws_vpc.main.id
}


output "public_subnet_ids" {
  value = local.public_subnet_ids
}


output "public_subnet_azs" {
  value = values(aws_subnet.public)[*].availability_zone
}