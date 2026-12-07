variable "region" {
  type        = string
  description = "Region Name"

}


variable "bucket_name" {
  type        = string
  description = "name_for_bucket"
}


variable "aws_profile" {
  type    = string
  default = "default"
}