# Fake AWS: nothing real is contacted.
# The mock does not know what a real ARN looks like, so we give it valid-looking fake ones.
mock_provider "aws" {
  mock_resource "aws_iam_policy" {
    defaults = {
      arn = "arn:aws:iam::123456789012:policy/mock-policy"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock-role"
    }
  }
}

# Test 1: pure configuration checks
run "two_azs_with_public_and_private_subnets" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private) == 2
    error_message = "Need 2 public and 2 private subnets."
  }

  assert {
    condition     = aws_subnet.public[0].availability_zone != aws_subnet.public[1].availability_zone
    error_message = "Public subnets must be in different AZs."
  }

  assert {
    condition     = aws_subnet.private[0].availability_zone != aws_subnet.private[1].availability_zone
    error_message = "Private subnets must be in different AZs."
  }

  assert {
    condition     = length(aws_nat_gateway.main) == 2
    error_message = "Need one NAT Gateway per AZ."
  }

  assert {
    condition     = aws_instance.app.associate_public_ip_address == false
    error_message = "App instance must not get a public IP."
  }
}

# Test 2: wiring between resources (the mock generates fake IDs in memory)
run "routing_and_placement_wiring" {
  command = apply

  assert {
    condition     = aws_instance.app.subnet_id == aws_subnet.private[0].id
    error_message = "App instance must live in a private subnet."
  }

  assert {
    condition     = aws_nat_gateway.main[0].subnet_id == aws_subnet.public[0].id && aws_nat_gateway.main[1].subnet_id == aws_subnet.public[1].id
    error_message = "NAT Gateways must sit in the public subnets."
  }

  assert {
    condition     = aws_route.public_internet.gateway_id == aws_internet_gateway.main.id
    error_message = "Public route must go to the Internet Gateway."
  }

  assert {
    condition     = aws_route.private_nat[0].nat_gateway_id == aws_nat_gateway.main[0].id && aws_route.private_nat[1].nat_gateway_id == aws_nat_gateway.main[1].id
    error_message = "Each private route table must use the NAT in its own AZ."
  }
}
