# Resources that could incur charges if deployed
| Resource | Charge |
|---|---|
| NAT Gateway x2 | Hourly charge + per-GB processed (the biggest cost) |
| Elastic IP x2 | Public IPv4 addresses are charged hourly |
| EC2 instance (t3.micro) | Hourly compute |
| EBS root volume | Per GB-month |
| Data transfer | Out to the internet / cross-AZ |

Free: VPC, subnets, route tables, Internet Gateway, security groups, IAM role/policy.
Check the AWS pricing pages for current rates. Nothing was deployed.
