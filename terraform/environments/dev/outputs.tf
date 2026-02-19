output "vpc_name" {
  description = "VPC network name"
  value       = module.vpc.vpc_name
}

output "gke_cluster_name" {
  description = "GKE cluster name"
  value       = module.gke.cluster_name
}

output "cloud_sql_instance" {
  description = "Cloud SQL instance name"
  value       = module.cloud_sql.instance_name
}

output "storage_bucket" {
  description = "GCS bucket name"
  value       = module.storage.bucket_name
}

output "app_sa_email" {
  description = "Application service account email"
  value       = module.iam.app_sa_email
}
