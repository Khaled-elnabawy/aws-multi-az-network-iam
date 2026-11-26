locals {
  bucket_arn = "arn:aws:s3:::${var.s3_bucket_name}"
  prefix_arn = "arn:aws:s3:::${var.s3_bucket_name}/${var.s3_prefix}*"
}

# Role that only EC2 can assume
resource "aws_iam_role" "app" {
  name = "task2-app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = ["sts:AssumeRole"]
    }]
  })
}

# Read-only access to ONE prefix of ONE bucket
resource "aws_iam_policy" "s3_read" {
  name = "task2-s3-readonly-prefix"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadObjectsUnderPrefix"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = [local.prefix_arn]
      },
      {
        Sid      = "ListOnlyThePrefix"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = [local.bucket_arn]
        Condition = {
          StringLike = { "s3:prefix" = ["${var.s3_prefix}*"] }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "app_s3_read" {
  role       = aws_iam_role.app.name
  policy_arn = aws_iam_policy.s3_read.arn
}

# Instance profile = the "wrapper" that attaches the role to EC2
resource "aws_iam_instance_profile" "app" {
  name = "task2-app-profile"
  role = aws_iam_role.app.name
}
