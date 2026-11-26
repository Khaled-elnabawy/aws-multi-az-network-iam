variable "aws_region" {
  description = "AWS region used for the design"
  type        = string
  default     = "eu-west-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Two Availability Zones"
  type        = list(string)
  default     = ["eu-west-1a", "eu-west-1b"]
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs (one per AZ)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs (one per AZ)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "ami_id" {
  description = "Placeholder AMI ID (never deployed)"
  type        = string
  default     = "ami-0123456789abcdef0"
}

variable "instance_type" {
  description = "Instance type of the app server"
  type        = string
  default     = "t3.micro"
}

variable "db_port" {
  description = "Database port (PostgreSQL)"
  type        = number
  default     = 5432
}

variable "s3_bucket_name" {
  description = "Bucket the app is allowed to read from"
  type        = string
  default     = "example-task2-bucket"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.s3_bucket_name))
    error_message = "s3_bucket_name must be a valid S3 bucket name."
  }
}

variable "s3_prefix" {
  description = "The only prefix (folder) the app may read, e.g. reports/"
  type        = string
  default     = "reports/"

  validation {
    condition     = length(var.s3_prefix) > 1 && endswith(var.s3_prefix, "/") && !startswith(var.s3_prefix, "/")
    error_message = "s3_prefix must be non-empty, end with '/', and not start with '/'."
  }
}
