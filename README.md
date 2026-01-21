# Data Ingestion Tool - Cloud Infrastructure

Terraform configuration for provisioning AWS infrastructure.

> **Main Documentation**: See [data-ingestion-tool](https://github.com/rpdevelops/data-ingestion-tool) for architecture overview and system flow.

---

## Infrastructure Components

| Component | Service | Configuration |
|-----------|---------|---------------|
| Compute | ECS Fargate | API, Frontend, Worker services |
| Load Balancer | ALB | SSL termination, host-based routing |
| Database | RDS PostgreSQL | db.t3.micro, private subnets |
| Storage | S3 | Private bucket, server-side encryption |
| Queue | SQS | Standard queue + DLQ |
| Auth | Cognito | User Pool + Identity Pool |
| Registry | ECR | Docker image repositories |
| Observability | CloudWatch | Logs, metrics, alarms |
| Secrets | Secrets Manager | Database credentials |

---

## Quick Start

### Prerequisites

- AWS CLI configured
- Terraform >= 1.5
- Domain configured in Cloudflare (for DNS)

### Deploy

```bash
# Initialize
terraform init

# Configure (copy and edit)
cp envs/prod.tfvars.example envs/prod.tfvars

# Review changes
terraform plan -var-file=envs/prod.tfvars

# Apply
terraform apply -var-file=envs/prod.tfvars

# Get outputs for application configuration
terraform output
```

### Required Configuration

Edit `envs/prod.tfvars`:

```hcl
# Must be globally unique
s3_bucket_name = "data-ingestion-csv-prod-yourname-2025"

# Database password
db_master_password = "YourSecurePassword123!"

# Your IP for RDS access (development)
local_development_cidrs = {
  "home" = "YOUR_IP/32"
}
```

---

## Module Structure

```
data-ingestion-infra/
├── modules/
│   ├── network/     # VPC, subnets, security groups, NAT
│   ├── alb/         # Load balancer, SSL, target groups
│   ├── rds/         # PostgreSQL instance
│   ├── s3/          # CSV storage bucket
│   ├── sqs/         # Job queue + DLQ
│   ├── cognito/     # User Pool, Identity Pool
│   ├── iam/         # Task roles and policies
│   ├── cloudwatch/  # Log groups, alarms
│   ├── ecr/         # Docker repositories
│   └── ecs/         # Cluster, services, task definitions
├── envs/
│   └── prod.tfvars  # Production config (gitignored)
├── main.tf
├── variables.tf
├── outputs.tf
└── backend.tf
```

---

## Key Outputs

| Output | Description |
|--------|-------------|
| `alb_dns_name` | ALB DNS for Cloudflare CNAME |
| `cognito_user_pool_id` | For application auth |
| `cognito_user_pool_client_id` | For application auth |
| `database_endpoint` | RDS connection endpoint |
| `s3_bucket_name` | CSV upload bucket |
| `sqs_queue_url` | Job queue URL |
| `local_development_env_vars` | Environment template |

---

## Security

- **Network**: ECS tasks in private subnets, ALB in public subnets
- **IAM**: Least-privilege roles per service
- **Encryption**: TLS in transit, AES-256 at rest
- **Secrets**: Database credentials in Secrets Manager
- **RDS Access**: Security group whitelisting for development

---

## Architectural Decision Records (ADRs)

### ADR-001: Fargate over EC2

**Decision**: Use ECS Fargate instead of ECS on EC2.

**Rationale**:
- No infrastructure management
- Pay-per-use pricing
- Sufficient for workload requirements

**Trade-offs**:
- Higher per-container cost at scale
- Less control over infrastructure

---

### ADR-002: ALB over NLB

**Decision**: Use Application Load Balancer.

**Rationale**:
- Layer 7 routing (host-based for api.* and app.*)
- Native SSL termination with ACM
- HTTP to HTTPS redirect

---

### ADR-003: RDS PostgreSQL over DynamoDB

**Decision**: Use relational database.

**Rationale**:
- Relational data model fits domain (foreign keys)
- ACID transactions for job state management
- Complex queries for issue resolution

---

### ADR-004: SQS over EventBridge

**Decision**: Use SQS Standard Queue.

**Rationale**:
- Simple point-to-point communication
- Built-in retry with DLQ
- Worker-controlled consumption rate

---

### ADR-005: Private Subnets for ECS

**Decision**: Deploy ECS tasks behind ALB.

**Rationale**:
- No direct internet exposure
- ALB provides SSL termination
- Reduced attack surface

---

### ADR-006: Single Environment

**Decision**: Single production environment.

**Rationale**:
- Cost optimization for portfolio project
- Local development connects to AWS services
- Faster iteration

**Note**: Not recommended for real production systems.

---

## Destroy Infrastructure

```bash
# Warning: Deletes all resources
terraform destroy -var-file=envs/prod.tfvars
```

**Note**: Disable RDS deletion protection first if enabled.

---

## Related Repositories

- [data-ingestion-tool](https://github.com/rpdevelops/data-ingestion-tool) - Main documentation
- [data-ingestion-backend](https://github.com/rpdevelops/data-ingestion-backend) - FastAPI API
- [data-ingestion-worker](https://github.com/rpdevelops/data-ingestion-worker) - Async processor
- [data-ingestion-frontend](https://github.com/rpdevelops/data-ingestion-frontend) - Next.js UI
