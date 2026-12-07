#====================DJANGO=====================
resource "aws_security_group" "django" {
  name        = "django"
  description = "Allow all "
  vpc_id      = local.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "allow_all" {
  security_group_id = aws_security_group.django.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "django" {
  security_group_id = aws_security_group.django.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

#==================POSTGRES====================

resource "aws_security_group" "postgres" {
  name        = "postgres"
  description = "postgress allow inbound only 5432 from django sg and allow inbound 22 from admin ip // outbound allow all"
  vpc_id      = local.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "postgres_db" {
  security_group_id            = aws_security_group.postgres.id
  referenced_security_group_id = aws_security_group.django.id
  from_port                    = 5432
  ip_protocol                  = "tcp"
  to_port                      = 5432
}


resource "aws_vpc_security_group_ingress_rule" "postgres_ssh" {
  security_group_id = aws_security_group.postgres.id
  cidr_ipv4         = var.admin_ip_cidr
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "postgres" {
  security_group_id = aws_security_group.postgres.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}