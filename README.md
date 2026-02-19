# GCP Infrastructure Platform

An enterprise-grade Infrastructure-as-Code platform for provisioning and managing Google Cloud Platform resources for a banking environment. Automates cloud service delivery with Terraform, CI/CD pipelines, Kubernetes workload management, and comprehensive observability.

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    CI/CD Pipeline                        │
│  GitHub Actions ──▶ Terraform Cloud ──▶ GCP Resources   │
│  Jenkins / Harness     (Plan & Apply)                   │
└────────────────────────┬────────────────────────────────┘
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
    ┌──────────┐   ┌──────────┐   ┌──────────┐
    │   Dev    │   │ Staging  │   │   Prod   │
    │  (GCP)   │   │  (GCP)   │   │  (GCP)   │
    └────┬─────┘   └────┬─────┘   └────┬─────┘
         │              │              │
    ┌────┴──────────────┴──────────────┴────┐
    │          Shared Infrastructure         │
    │  VPC Networks  │  IAM  │  Monitoring  │
    │  GKE Clusters  │  Cloud SQL  │  GCS   │
    └───────────────────────────────────────┘
```

## Tech Stack

| Component | Technology |
|-----------|------------|
| **Cloud Provider** | Google Cloud Platform (GCP) |
| **Infrastructure as Code** | Terraform 1.7+ |
| **Container Orchestration** | Google Kubernetes Engine (GKE) |
| **CI/CD** | GitHub Actions, Jenkins, Harness, Terraform Cloud |
| **Scripting** | Python 3.11+, Bash |
| **Database** | Cloud SQL (PostgreSQL) |
| **Monitoring** | Prometheus, Grafana, Google Cloud Monitoring |
| **Security** | IAM, Workload Identity, Secret Manager |
| **Networking** | VPC, Cloud NAT, Private Service Access |

## Project Structure

```
gcp-infrastructure-platform/
├── terraform/
│   ├── modules/                    # Reusable Terraform modules
│   │   ├── gke-cluster/           # GKE cluster provisioning
│   │   ├── cloud-sql/             # Cloud SQL database instances
│   │   ├── vpc-network/           # VPC networking & firewall
│   │   ├── cloud-storage/         # GCS bucket management
│   │   ├── iam/                   # IAM roles & service accounts
│   │   └── monitoring/            # Monitoring & alerting
│   └── environments/              # Environment-specific configs
│       ├── dev/
│       ├── staging/
│       └── prod/
├── scripts/                       # Automation scripts (Python/Bash)
├── ci-cd/                         # Pipeline configurations
│   ├── jenkins/                   # Jenkinsfile
│   ├── github-actions/            # Reusable workflow templates
│   └── harness/                   # Harness pipeline config
├── kubernetes/                    # K8s manifests (Kustomize)
│   ├── base/
│   └── overlays/
├── monitoring/                    # Observability configs
└── .github/workflows/             # GitHub Actions CI/CD
```

## Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/) >= 1.7
- [Google Cloud SDK](https://cloud.google.com/sdk) (`gcloud`)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- Python 3.11+ (for automation scripts)
- A GCP project with billing enabled

### Setup

```bash
# Authenticate with GCP
gcloud auth application-default login

# Set your project
export GCP_PROJECT_ID="your-project-id"
gcloud config set project $GCP_PROJECT_ID

# Enable required APIs
./scripts/enable_apis.sh

# Initialize Terraform for dev environment
cd terraform/environments/dev
terraform init
terraform plan
terraform apply
```

### Deploy Infrastructure

```bash
# Deploy to dev
cd terraform/environments/dev
terraform plan -out=plan.tfplan
terraform apply plan.tfplan

# Deploy to staging
cd terraform/environments/staging
terraform plan -out=plan.tfplan
terraform apply plan.tfplan

# Deploy to production (requires approval)
cd terraform/environments/prod
terraform plan -out=plan.tfplan
terraform apply plan.tfplan
```

## Terraform Modules

### VPC Network
Creates a custom VPC with private subnets, Cloud NAT for egress, firewall rules, and Private Service Access for managed services.

### GKE Cluster
Provisions a private GKE cluster with Workload Identity, auto-scaling node pools, and network policies enabled.

### Cloud SQL
Deploys Cloud SQL PostgreSQL instances with high availability, automated backups, private networking, and read replicas.

### Cloud Storage
Manages GCS buckets with lifecycle policies, versioning, encryption, and IAM bindings.

### IAM
Creates service accounts, custom roles, and Workload Identity bindings following the principle of least privilege.

### Monitoring
Configures uptime checks, alert policies, notification channels, and custom dashboards via Google Cloud Monitoring.

## CI/CD Pipelines

The platform supports multiple CI/CD tools:

| Tool | Use Case | Config |
|------|----------|--------|
| **GitHub Actions** | Primary CI/CD for Terraform | `.github/workflows/` |
| **Jenkins** | Enterprise pipeline integration | `ci-cd/jenkins/` |
| **Harness** | Deployment orchestration | `ci-cd/harness/` |
| **Terraform Cloud** | State management & plan/apply | Remote backend config |

### Pipeline Workflow

```
PR Created → terraform fmt → terraform validate → terraform plan → Review
Merge to main → terraform plan → Approval → terraform apply → Verify
```

## Observability

- **Prometheus** — Metric collection for GKE workloads
- **Grafana** — Dashboard visualisation for infrastructure and application metrics
- **Google Cloud Monitoring** — Native GCP uptime checks and alert policies
- **Structured Logging** — JSON-formatted logs shipped to Cloud Logging

## Security

- **Least Privilege IAM** — Custom roles scoped to specific resources
- **Workload Identity** — Kubernetes-to-GCP auth without service account keys
- **Private Clusters** — GKE nodes have no public IPs
- **Secret Manager** — Sensitive values managed via GCP Secret Manager
- **Firewall Rules** — Deny-all default with explicit allow rules

## Environments

| Environment | Purpose | Auto-Deploy |
|-------------|---------|-------------|
| **dev** | Development & experimentation | On PR merge |
| **staging** | Pre-production validation | On release branch |
| **prod** | Production workloads | Manual approval |

## Configuration

Key variables for each environment:

| Variable | Description | Example |
|----------|-------------|---------|
| `project_id` | GCP project ID | `lbg-platform-dev` |
| `region` | GCP region | `europe-west2` |
| `environment` | Environment name | `dev`, `staging`, `prod` |
| `gke_node_count` | GKE node pool size | `3` |
| `db_tier` | Cloud SQL machine type | `db-custom-2-8192` |

## Testing

```bash
# Format check
terraform fmt -check -recursive

# Validate configuration
terraform validate

# Run automation script tests
python -m pytest scripts/tests/ -v

# Lint Terraform
tflint --recursive
```

## License

MIT License
