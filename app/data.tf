data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket  = var.state_bucket
    key     = "network/terraform.tfstate"
    region  = var.region
    profile = var.aws_profile
  }
}


data "aws_ami" "ubuntu_EU-CENTRAL-1" {
  owners      = ["099720109477"]
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}


