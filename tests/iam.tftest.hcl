mock_provider "aws" {}

# BONUS: no wildcard actions, no wildcard resources
run "no_overly_broad_iam_actions" {
  command = plan

  assert {
    condition = alltrue([
      for s in jsondecode(aws_iam_policy.s3_read.policy).Statement :
      alltrue([for a in s.Action : !endswith(a, "*")])
    ])
    error_message = "IAM policy contains a wildcard action (e.g. s3:* or *)."
  }

  assert {
    condition = alltrue([
      for s in jsondecode(aws_iam_policy.s3_read.policy).Statement :
      alltrue([for r in s.Resource : r != "*"])
    ])
    error_message = "IAM policy contains Resource = '*'."
  }
}

run "policy_is_read_only_and_scoped_to_prefix" {
  command = plan

  assert {
    condition     = length(jsondecode(aws_iam_policy.s3_read.policy).Statement[0].Action) == 1 && jsondecode(aws_iam_policy.s3_read.policy).Statement[0].Action[0] == "s3:GetObject"
    error_message = "First statement must allow only s3:GetObject."
  }

  assert {
    condition     = length(jsondecode(aws_iam_policy.s3_read.policy).Statement[0].Resource) == 1 && jsondecode(aws_iam_policy.s3_read.policy).Statement[0].Resource[0] == "arn:aws:s3:::example-task2-bucket/reports/*"
    error_message = "GetObject must be limited to the configured bucket prefix."
  }
}

run "trust_policy_only_allows_ec2" {
  command = plan

  assert {
    condition     = jsondecode(aws_iam_role.app.assume_role_policy).Statement[0].Principal.Service == "ec2.amazonaws.com"
    error_message = "Only EC2 may assume this role."
  }
}

# A prefix without a trailing slash must be rejected by variable validation
run "rejects_bad_prefix" {
  command = plan

  variables {
    s3_prefix = "reports"
  }

  expect_failures = [var.s3_prefix]
}
