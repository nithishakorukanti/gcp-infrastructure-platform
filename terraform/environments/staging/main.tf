/**
 * Staging Environment
 * Pre-production environment that mirrors prod configuration
 * with reduced capacity.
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
    prefix = "staging"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

module "vpc" {
  source = "../../modules/vpc-network"

  project_id   = var.project_id
  region       = var.region
  environment  = "staging"
  subnet_cidr  = "10.20.0.0/20"
  pods_cidr    = "10.24.0.0/14"
  services_cidr = "10.28.0.0/20"
}

module "gke" {
  source = "../../modules/gke-cluster"

  project_id          = var.project_id
  region              = var.region
  environment         = "staging"
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.subnet_id
  pods_range_name     = module.vpc.pods_range_name
  services_range_name = module.vpc.services_range_name
  node_count          = 2
  min_node_count      = 2
  max_node_count      = 5
  machine_type        = "e2-standard-4"
  disk_size_gb        = 100
}

module "cloud_sql" {
  source = "../../modules/cloud-sql"

  project_id             = var.project_id
  region                 = var.region
  environment            = "staging"
  vpc_id                 = module.vpc.vpc_id
  private_vpc_connection = module.vpc.vpc_id
  db_tier                = "db-custom-2-8192"
  disk_size_gb           = 20
  db_password            = var.db_password
}

module "storage" {
  source = "../../modules/cloud-storage"

  project_id    = var.project_id
  region        = var.region
  environment   = "staging"
  bucket_name   = "app-data"
  storage_class = "STANDARD"
}

module "iam" {
  source = "../../modules/iam"

  project_id          = var.project_id
  environment         = "staging"
  k8s_namespace       = "default"
  k8s_service_account = "app-sa"
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_id           = var.project_id
  environment          = "staging"
  alert_email          = var.alert_email
  error_rate_threshold = 20
}
