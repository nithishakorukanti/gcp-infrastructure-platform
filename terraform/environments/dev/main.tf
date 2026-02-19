/**
 * Dev Environment
 * Provisions development infrastructure with cost-optimised settings.
 */

terraform {
  required_version = ">= 1.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  backend "gcs" {
    bucket = "lbg-platform-terraform-state"
    prefix = "dev"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# VPC Network
module "vpc" {
  source = "../../modules/vpc-network"

  project_id   = var.project_id
  region       = var.region
  environment  = "dev"
  subnet_cidr  = "10.10.0.0/20"
  pods_cidr    = "10.14.0.0/14"
  services_cidr = "10.18.0.0/20"
}

# GKE Cluster
module "gke" {
  source = "../../modules/gke-cluster"

  project_id          = var.project_id
  region              = var.region
  environment         = "dev"
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.subnet_id
  pods_range_name     = module.vpc.pods_range_name
  services_range_name = module.vpc.services_range_name
  node_count          = 1
  min_node_count      = 1
  max_node_count      = 3
  machine_type        = "e2-standard-2"
  disk_size_gb        = 50
}

# Cloud SQL
module "cloud_sql" {
  source = "../../modules/cloud-sql"

  project_id             = var.project_id
  region                 = var.region
  environment            = "dev"
  vpc_id                 = module.vpc.vpc_id
  private_vpc_connection = module.vpc.vpc_id
  db_tier                = "db-custom-1-3840"
  disk_size_gb           = 10
  db_password            = var.db_password
}

# Cloud Storage
module "storage" {
  source = "../../modules/cloud-storage"

  project_id    = var.project_id
  region        = var.region
  environment   = "dev"
  bucket_name   = "app-data"
  storage_class = "STANDARD"
}

# IAM
module "iam" {
  source = "../../modules/iam"

  project_id          = var.project_id
  environment         = "dev"
  k8s_namespace       = "default"
  k8s_service_account = "app-sa"
}

# Monitoring
module "monitoring" {
  source = "../../modules/monitoring"

  project_id           = var.project_id
  environment          = "dev"
  alert_email          = var.alert_email
  error_rate_threshold = 50
}
