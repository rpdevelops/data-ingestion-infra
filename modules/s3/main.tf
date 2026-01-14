terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# S3 Bucket for CSV files
resource "aws_s3_bucket" "csv" {
  bucket = var.bucket_name

  tags = {
    Name = "${var.project_name}-csv-bucket"
  }
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "csv" {
  bucket = aws_s3_bucket.csv.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "csv" {
  bucket = aws_s3_bucket.csv.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Versioning
resource "aws_s3_bucket_versioning" "csv" {
  bucket = aws_s3_bucket.csv.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Disabled"
  }
}

# Lifecycle rules (for dev environment cleanup)
resource "aws_s3_bucket_lifecycle_configuration" "csv" {
  count  = var.enable_lifecycle_cleanup ? 1 : 0
  bucket = aws_s3_bucket.csv.id

  rule {
    id     = "cleanup-old-files"
    status = "Enabled"

    filter {
      prefix = ""  # Apply to all objects
    }

    expiration {
      days = var.lifecycle_expiration_days
    }
  }
}

# Note: Access control is managed via IAM roles/policies
# Bucket policy is not needed as IAM policies on ECS task roles provide access
