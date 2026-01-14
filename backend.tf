# Terraform Backend Configuration
# Uncomment and configure for remote state management
# For initial setup, you can use local state, then migrate to S3

# terraform {
#   backend "s3" {
#     bucket         = "your-terraform-state-bucket"
#     key            = "data-ingestion/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"
#   }
# }

# For now, using local state
# To enable remote state:
# 1. Create an S3 bucket for Terraform state
# 2. Create a DynamoDB table for state locking
# 3. Uncomment the backend block above
# 4. Run: terraform init -migrate-state
