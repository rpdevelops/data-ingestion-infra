# Data Ingestion Tool - Infrastructure as Code

Terraform configuration for provisioning AWS infrastructure for the Data Ingestion Tool.

## Architecture

This infrastructure provisions AWS resources for a production environment. Local development (backend, worker, frontend) connects to these AWS services:

- **VPC** with public and private subnets
- **RDS PostgreSQL** (db.t3.micro) - Database for the application
- **S3** - Private bucket for CSV file storage
- **SQS** - Standard queue with Dead Letter Queue for job processing
- **Cognito** - User Pool and Identity Pool for authentication
- **IAM** - Roles and policies for service access
- **CloudWatch** - Logs and alarms

**Note**: ECS/ECR modules are included but not actively used (local development architecture).

## Prerequisites

1. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```

2. **Terraform** installed (>= 1.5)
   ```bash
   terraform version
   ```

3. **AWS Account** with appropriate permissions (AdministratorAccess recommended for initial setup)

4. **IAM User** with access keys configured (see AWS Console → IAM → Users)

## Quick Start

### 1. Configure Variables

Copy and edit `envs/prod.tfvars`:

**⚠️ IMPORTANT - Values you MUST change:**

- `s3_bucket_name`: Must be globally unique (e.g., `data-ingestion-csv-prod-yourname-2025`)
- `db_master_password`: Strong password for database
- `local_development_cidrs`: Add your public IP address for RDS access
  ```hcl
  local_development_cidrs = {
    "home" = "YOUR_IP_ADDRESS/32"  # Get from https://whatismyipaddress.com/
  }
  ```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Plan Infrastructure

```bash
terraform plan -var-file=envs/prod.tfvars
```

### 4. Apply Infrastructure

```bash
terraform apply -var-file=envs/prod.tfvars
```

Type `yes` when prompted.

### 5. Get Outputs

After successful deployment:

```bash
terraform output
```

Key outputs:
- `cognito_user_pool_id` - For frontend/backend authentication
- `cognito_user_pool_client_id` - For frontend/backend authentication
- `database_endpoint` - RDS connection endpoint
- `database_url` - Database connection URL (sensitive)
- `s3_bucket_name` - S3 bucket name
- `sqs_queue_url` - SQS queue URL
- `local_development_env_vars` - Environment variables template for local development

### 6. Create Database Schema

After RDS is created, run the database schema:

```bash
# From the project root
PGPASSWORD='YOUR_DB_PASSWORD' psql \
  -h $(terraform -chdir=data-ingestion-infra output -raw database_endpoint | cut -d: -f1) \
  -p 5432 \
  -U dbadmin \
  -d ingestion_db \
  -f Database_Create.SQL
```

Or use the database endpoint from Terraform outputs directly.

## Module Structure

```
data-ingestion-infra/
├── modules/
│   ├── network/     # VPC, subnets, security groups, internet gateway, NAT gateway
│   ├── rds/         # PostgreSQL database instance
│   ├── s3/          # CSV storage bucket
│   ├── sqs/         # Job queue and Dead Letter Queue
│   ├── cognito/     # User Pool, User Pool Client, Identity Pool
│   ├── iam/         # IAM roles and policies
│   ├── cloudwatch/  # Log groups and alarms
│   ├── ecr/         # Docker image repositories (not actively used)
│   └── ecs/         # ECS cluster and services (not actively used)
├── envs/
│   └── prod.tfvars  # Production configuration (DO NOT COMMIT - contains sensitive data)
├── main.tf          # Main configuration
├── variables.tf     # Variable definitions
├── outputs.tf       # Output values
├── backend.tf       # Backend configuration (optional)
└── .gitignore       # Git ignore rules
```

## Configuration

### Key Variables

- `aws_region`: AWS region (default: `eu-central-1`)
- `database_name`: Database name (default: `ingestion_db`)
- `db_master_username`: Database master username (default: `dbadmin`)
- `db_master_password`: Database password (REQUIRED, sensitive)
- `db_instance_class`: RDS instance class (default: `db.t3.micro`)
- `s3_bucket_name`: S3 bucket name (REQUIRED, must be globally unique)
- `local_development_cidrs`: Map of CIDR blocks for local development RDS access
- `db_publicly_accessible`: Enable public access for RDS (default: `true` for local dev)

### Security Notes

- **Never commit `.tfvars` files** - They contain sensitive data (passwords, keys)
- Use AWS Secrets Manager for production passwords
- Review IAM policies regularly
- Enable MFA for production AWS accounts
- RDS is configured for public access (for local development) - use Security Groups to restrict access

## Database Setup

After infrastructure is deployed:

1. Get database connection info:
   ```bash
   terraform output database_endpoint
   terraform output database_url  # Contains password, marked as sensitive
   ```

2. Run database schema:
   ```bash
   psql -h <endpoint> -U dbadmin -d ingestion_db -f ../Database_Create.SQL
   ```

3. Verify tables were created:
   ```bash
   psql -h <endpoint> -U dbadmin -d ingestion_db -c "\dt"
   ```

## Local Development Setup

After deploying infrastructure, configure your local environment:

1. Get environment variables from Terraform outputs:
   ```bash
   terraform output local_development_env_vars
   ```

2. Create `.env` files for backend, worker, and frontend with the output values.

3. Update `DATABASE_URL` with the actual password (outputs show template with placeholders).

## Remote State (Optional)

For team collaboration, configure remote state in S3:

1. Create S3 bucket for Terraform state
2. Create DynamoDB table for state locking
3. Update `backend.tf` with your bucket and table names
4. Re-initialize: `terraform init -migrate-state`

## Destroying Infrastructure

⚠️ **Warning**: This will delete all resources!

```bash
terraform destroy -var-file=envs/prod.tfvars
```

**Note**: If RDS has `deletion_protection = true`, set it to `false` in `prod.tfvars` and apply before destroying.

## Troubleshooting

### RDS Connection Timeout

- Verify your IP is in `local_development_cidrs` in `prod.tfvars`
- Check Security Group allows inbound traffic on port 5432 from your IP
- Verify RDS `publicly_accessible = true`
- Ensure RDS is in public subnets (check DB Subnet Group)

### Terraform State Locked

If using DynamoDB for state locking:
```bash
aws dynamodb delete-item \
  --table-name terraform-state-lock \
  --key '{"LockID":{"S":"<lock-id>"}}'
```

### Invalid Credentials

- Verify AWS credentials: `aws sts get-caller-identity`
- Check IAM user has necessary permissions
- Verify region matches in AWS CLI and `prod.tfvars`

## Cost Optimization

- **RDS**: Using db.t3.micro (free tier eligible for first year)
- **S3**: Lifecycle rules can be configured to auto-delete old files
- **NAT Gateway**: Consider disabling for development to save costs
- **ECS/ECR**: Not actively used (local development)

## Support

For architecture details, see the main `AGENT.md` documentation in the project root.
