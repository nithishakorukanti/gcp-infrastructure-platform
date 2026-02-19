output "vpc_id" {
  description = "The ID of the VPC"
  value       = google_compute_network.vpc.id
}

output "vpc_name" {
  description = "The name of the VPC"
  value       = google_compute_network.vpc.name
}

output "subnet_id" {
  description = "The ID of the private subnet"
  value       = google_compute_subnetwork.private.id
}

output "subnet_name" {
  description = "The name of the private subnet"
  value       = google_compute_subnetwork.private.name
}

output "pods_range_name" {
  description = "Name of the secondary range for GKE pods"
  value       = "gke-pods"
}

output "services_range_name" {
  description = "Name of the secondary range for GKE services"
  value       = "gke-services"
}
