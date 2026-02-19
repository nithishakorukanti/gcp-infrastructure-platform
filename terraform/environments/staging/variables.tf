variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "lbg-platform-staging"
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-west2"
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "alert_email" {
  description = "Email for alert notifications"
  type        = string
  default     = "staging-alerts@example.com"
}
