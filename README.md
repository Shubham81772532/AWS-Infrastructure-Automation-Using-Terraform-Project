# Terraform Assignment — AWS Infrastructure

This project provisions a production-ready AWS infrastructure using Terraform modules. It deploys a containerized application using ECS Fargate behind an Application Load Balancer, backed by a PostgreSQL RDS database — all within a custom VPC.

---

## Architecture Overview

```
Internet
   │
   ▼
Application Load Balancer (ALB)  ← Public Subnets
   │
   ▼
ECS Fargate Service (nginx)      ← Private Subnets
   │
   ▼
RDS PostgreSQL (Multi-AZ)        ← Private Subnets
```

---

## Project Structure

```
terraform-Assigment/
├── main.tf                  # Root module — wires all modules together
├── variables.tf             # Root-level variable declarations
├── terraform.tfvars         # Variable values (region, CIDRs, credentials)
├── modules/
│   ├── VPC/                 # Networking — VPC, subnets, IGW, NAT, route tables
│   │   ├── vpcmain.tf
│   │   ├── vpcvariable.tf
│   │   └── output.tf
│   ├── ALB/                 # Application Load Balancer + security group + listener
│   │   ├── albmain.tf
│   │   ├── alb-sg.tf
│   │   ├── albvariable.tf
│   │   └── output.tf
│   ├── ECS/                 # ECS Cluster, Task Definition, Fargate Service
│   │   ├── ecsmain.tf
│   │   ├── ecs_sg.tf
│   │   ├── ecsvariable.tf
│   │   └── output.tf
│   └── RDB/                 # RDS PostgreSQL + subnet group + security group
│       ├── rdbmain.tf
│       ├── rdb-sg.tf
│       ├── rdbvariable.tf
│       └── rdboutput.tf
```

---

## Modules

### VPC Module (`modules/VPC`)
- Creates a VPC with the specified CIDR block
- Provisions public and private subnets across multiple availability zones
- Attaches an Internet Gateway for public subnet internet access
- Creates a NAT Gateway (with Elastic IP) for private subnet outbound access
- Sets up public and private route tables with appropriate associations

### ALB Module (`modules/ALB`)
- Deploys an internet-facing Application Load Balancer in public subnets
- Creates a security group allowing inbound HTTP (port 80) from the internet
- Configures an HTTP listener on port 80 forwarding to a target group
- Target group uses `ip` target type for ECS Fargate compatibility with health checks on `/`

### ECS Module (`modules/ECS`)
- Creates an ECS cluster
- Provisions an IAM execution role with `AmazonECSTaskExecutionRolePolicy`
- Defines a Fargate task (256 CPU / 512 MB memory) running an `nginx` container
- Passes database connection details (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`) as environment variables
- Deploys an ECS service in private subnets, registered to the ALB target group
- Security group allows inbound port 80 only from the ALB security group

### RDB Module (`modules/RDB`)
- Creates an RDS PostgreSQL 15 instance (`db.t3.micro`, 20 GB storage)
- Deployed in private subnets via a DB subnet group
- Multi-AZ enabled for high availability
- Automated backups retained for 7 days
- Performance Insights enabled
- Security group allows inbound port 5432 only from the ECS security group

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0
- AWS CLI configured with appropriate credentials
- IAM permissions for VPC, EC2, ECS, RDS, IAM, and ELB resources

---

## Variables

| Variable               | Description                              | Default          |
|------------------------|------------------------------------------|------------------|
| `region`               | AWS region to deploy resources           | `ap-south-1`     |
| `vpc_cidr_block`       | CIDR block for the VPC                   | `10.0.0.0/16`    |
| `public_subnet_cidr`   | CIDR block for public subnet             | `10.0.1.0/24`    |
| `private_subnet_cidr`  | CIDR block for private subnet            | `10.0.2.0/24`    |
| `availability_zones`   | List of AZs for multi-AZ deployment      | `["ap-south-1a", "ap-south-1b"]` |
| `alb_name`             | Name of the Application Load Balancer    | `my-alb`         |
| `environment`          | Environment tag (e.g. dev, prod)         | `dev`            |
| `project`              | Project name tag                         | `Terraform-Project` |
| `db_username`          | RDS PostgreSQL username                  | —                |
| `db_password`          | RDS PostgreSQL password (sensitive)      | —                |

---

## Usage

### 1. Clone the repository
```bash
git clone <repository-url>
cd terraform-Assigment
```

### 2. Update variables
Edit `terraform.tfvars` with your values:
```hcl
db_username = "postgres"
db_password = "YourStrongPassword!"
region      = "ap-south-1"
```

##Application Access

Once deployed, access the application via:

http://<alb_dns_name>

Expected response:
Welcome to nginx!

### 3. Initialize Terraform
```bash
terraform init
```

### 4. Preview the plan
```bash
terraform plan
```

### 5. Apply the infrastructure
```bash
terraform apply
```
### 6. Destroy the infrastructure
```bash
terraform destroy
```

---

## Outputs

| Output              | Module | Description                        |
|---------------------|--------|------------------------------------|
| `vpc_id`            | VPC    | ID of the created VPC              |
| `public_subnet_ids` | VPC    | List of public subnet IDs          |
| `private_subnet_ids`| VPC    | List of private subnet IDs         |
| `igw_id`            | VPC    | Internet Gateway ID                |
| `nat_gateway_id`    | VPC    | NAT Gateway ID                     |
| `alb_dns_name`      | ALB    | DNS name of the load balancer      |
| `alb_arn`           | ALB    | ARN of the load balancer           |
| `target_group_arn`  | ALB    | ARN of the ALB target group        |
| `alb_security_group_id` | ALB | Security group ID of the ALB   |
| `ecs_cluster_name`  | ECS    | Name of the ECS cluster            |
| `ecs_cluster_arn`   | ECS    | ARN of the ECS cluster             |
| `ecs_sg_id`         | ECS    | Security group ID of ECS tasks     |
| `db_endpoint`       | RDB    | Endpoint of the RDS instance       |

---

## Security Notes

- The RDS instance is **not publicly accessible** — only reachable from ECS tasks via security group rules
- The ECS service runs in **private subnets** — only reachable via the ALB
- Database credentials are marked as **sensitive** in Terraform variables
- Consider using AWS Secrets Manager for `db_password` in production environments



## 📈 Future Enhancements

- HTTPS (SSL with ACM)  
- ECS Auto Scaling  
- Secrets Manager integration  
- CloudWatch monitoring  
- CI/CD pipeline  

---

## 👨‍💻 Author

Shubham Navale  
DevOps & Cloud Enthusiast 🚀