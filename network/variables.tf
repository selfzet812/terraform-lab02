variable "name" {
  type        = string
  description = "Tag Name"
}


variable "cidr" {
  type        = string
  description = "CIDR VPC"
}

variable "public_subnets" {
  type        = map(object({ cidr = string, az = string }))
  description = "map = (cidr = string , az = string)"
}

variable "region" {
  description = "Region"
  type        = string
}

locals {
  region = var.region
}

variable "aws_profile" {
  type    = string
  default = "default"
}