mock_provider "aws" {}

# BONUS: no rule may open the database port to the whole internet
run "no_public_database_ingress" {
  command = plan

  assert {
    condition = alltrue([
      for r in [
        aws_vpc_security_group_ingress_rule.app_from_vpc,
        aws_vpc_security_group_ingress_rule.db_from_app,
        ] : !(
        (r.cidr_ipv4 == "0.0.0.0/0" || r.cidr_ipv6 == "::/0")
        && r.from_port <= var.db_port
        && r.to_port >= var.db_port
      )
    ])
    error_message = "A security group rule exposes the database port to the internet."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.db_from_app.cidr_ipv4 != "0.0.0.0/0"
    error_message = "DB ingress must not use 0.0.0.0/0."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.db_from_app.from_port == var.db_port
    error_message = "DB rule must use the DB port."
  }
}
