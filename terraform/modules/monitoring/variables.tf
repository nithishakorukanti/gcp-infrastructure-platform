variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "alert_email" {
  description = "Email address for alert notifications"
  type        = string
  default     = "platform-alerts@example.com"
}

variable "app_domain" {
  description = "Application domain for uptime checks"
  type        = string
  default     = "app.example.com"
}

variable "error_rate_threshold" {
  description = "Error rate threshold for alerting (errors per minute)"
  type        = number
  default     = 10
}
