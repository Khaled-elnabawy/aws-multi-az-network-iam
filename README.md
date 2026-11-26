# AWS Multi-AZ Network Fabric & IAM Least Privilege (Terraform)

Terraform design for a two-AZ AWS VPC with public/private subnets, NAT Gateways,
an app instance in a private subnet, security groups, and a least-privilege IAM role.
**No cloud resources are created. No credentials are used. `terraform apply` is never run.**

## Architecture
See [docs/diagram.md](docs/diagram.md).

- VPC `10.0.0.0/16` across two AZs
- 2 public + 2 private subnets, Internet Gateway, one NAT Gateway per AZ
- App instance in a private subnet (no public IP)
- DB security group accepts traffic only from the app security group
- IAM role: read-only (`s3:GetObject`, `s3:ListBucket`) limited to one bucket prefix

## Requirements
- Terraform >= 1.7
- No AWS account or credentials needed

## How to run
```bash
terraform init
terraform fmt -recursive
terraform validate
terraform test
```
Tests use `mock_provider "aws"`, so they verify configuration assertions, not live AWS behavior.

## Tests
| File | Checks |
|------|--------|
| tests/network.tftest.hcl | Multi-AZ, NAT per AZ, app in private subnet, routing wiring |
| tests/security.tftest.hcl | Bonus: no public database ingress |
| tests/iam.tftest.hcl | Bonus: no wildcard IAM actions/resources, read-only prefix scope |

Latest output: [docs/mock-test-output.txt](docs/mock-test-output.txt)

## Documentation
- [Least-privilege explanation](docs/least-privilege.md)
- [Cost note](docs/cost-note.md)
