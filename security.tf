# ---------- App security group ----------
resource "aws_security_group" "app" {
  name        = "task2-app-sg"
  description = "App tier (private subnet)"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "task2-app-sg" }
}

# App accepts traffic only from inside the VPC
resource "aws_vpc_security_group_ingress_rule" "app_from_vpc" {
  security_group_id = aws_security_group.app.id
  description       = "App port from inside the VPC only"
  cidr_ipv4         = var.vpc_cidr
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
}

# App can reach the internet over HTTPS only (through the NAT)
resource "aws_vpc_security_group_egress_rule" "app_https_out" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS out via NAT"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# ---------- Database security group (no DB is created, SG only) ----------
resource "aws_security_group" "db" {
  name        = "task2-db-sg"
  description = "Database tier"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "task2-db-sg" }
}

# DB accepts traffic ONLY from the app security group, never from a CIDR
resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  description                  = "DB port from app SG only"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port
}
