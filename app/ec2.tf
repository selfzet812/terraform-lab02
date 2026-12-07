resource "aws_instance" "django" {
  ami                         = data.aws_ami.ubuntu_EU-CENTRAL-1.id
  instance_type               = var.instance_type
  subnet_id                   = local.public_subnet_ids[0]
  associate_public_ip_address = true
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  vpc_security_group_ids      = [aws_security_group.django.id]
  key_name                    = var.key_name
  root_block_device {
    volume_type = "gp3"
    encrypted   = true
  }
  tags = {
    Name = "Django"
  }
}

resource "aws_instance" "postgres" {
  ami                         = data.aws_ami.ubuntu_EU-CENTRAL-1.id
  instance_type               = var.instance_type
  subnet_id                   = local.public_subnet_ids[0]
  associate_public_ip_address = true
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  vpc_security_group_ids      = [aws_security_group.postgres.id]
  key_name                    = var.key_name
  root_block_device {
    volume_type = "gp3"
    encrypted   = true
  }
  tags = {
    Name = "Postgres"
  }
}

resource "aws_ebs_volume" "postgres_data" {
  type              = "gp3"
  encrypted         = true
  size              = var.postgres_ebs_size
  availability_zone = local.public_subnet_azs[0]
}

resource "aws_volume_attachment" "postgres" {
  device_name                    = "/dev/sdf"
  volume_id                      = aws_ebs_volume.postgres_data.id
  instance_id                    = aws_instance.postgres.id
  stop_instance_before_detaching = true
}