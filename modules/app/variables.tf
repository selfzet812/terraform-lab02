variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "subnet_az" {
  type = string
}

variable "admin_ip_cidr" {
  type        = string
  description = "your_ip"
  validation {
    condition     = var.admin_ip_cidr != "0.0.0.0/0"
    error_message = "admin ip cant be 0.0.0.0/32)))))"
  }
}

variable "key_name" {
  type        = string
  description = "name of access key"
}

variable "instance_type" {
  default     = "t3.small"
  description = "instance type"
  type        = string
}

variable "postgres_ebs_size" {
  default     = 20
  description = "ebs data postgres size"
  type        = number
}