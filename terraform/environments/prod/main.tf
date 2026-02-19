/**
 * Production Environment
 * Full production configuration with high availability,
 * read replicas, and strict security policies.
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
    prefix = "prod"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

module "vpc" {
  source = "../../modules/vpc-network"

  project_id    = var.project_id
  region        = var.region
  environment   = "prod"
  subnet_cidr   = "10.30.0.0/20"
  pods_cidr     = "10.34.0.0/14"
  services_cidr = "10.38.0.0/20"
}

module "gke" {
  source = "../../modules/gke-cluster"

  project_id          = var.project_id
  region              = var.region
  environment         = "prod"
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.subnet_id
  pods_range_name     = module.vpc.pods_range_name
  services_range_name = module.vpc.services_range_name
  node_count          = 3
  min_node_count      = 3
  max_node_count      = 10
  machine_type        = "e2-standard-4"
  disk_size_gb        = 100
}

module "cloud_sql" {
  source = "../../modules/cloud-sql"

  project_id             = var.project_id
  region                 = var.region
  environment            = "prod"
  vpc_id                 = module.vpc.vpc_id
  private_vpc_connection = module.vpc.vpc_id
  db_tier                = "db-custom-4-16384"
  disk_size_gb           = 50
  db_password            = var.db_password
}

module "storage" {
  source = "../../modules/cloud-storage"

  project_id         = var.project_id
  region             = var.region
  environment        = "prod"
  bucket_name        = "app-data"
  storage_class      = "STANDARD"
  lifecycle_age_days = 90
  delete_age_days    = 730
}

module "iam" {
  source = "../../modules/iam"

  project_id          = var.project_id
  environment         = "prod"
  k8s_namespace       = "production"
  k8s_service_account = "app-sa"
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_id           = var.project_id
  environment          = "prod"
  alert_email          = var.alert_email
  error_rate_threshold = 5
}
