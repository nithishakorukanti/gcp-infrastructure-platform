output "app_sa_email" {
  description = "Email of the application service account"
  value       = google_service_account.app_sa.email
}

output "cicd_sa_email" {
  description = "Email of the CI/CD service account"
  value       = google_service_account.cicd_sa.email
}

output "monitoring_sa_email" {
  description = "Email of the monitoring service account"
  value       = google_service_account.monitoring_sa.email
}

output "app_role_id" {
  description = "ID of the custom application role"
  value       = google_project_iam_custom_role.app_role.id
}
