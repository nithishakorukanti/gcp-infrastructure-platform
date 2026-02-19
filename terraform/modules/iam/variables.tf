variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "k8s_namespace" {
  description = "Kubernetes namespace for Workload Identity binding"
  type        = string
  default     = "default"
}

variable "k8s_service_account" {
  description = "Kubernetes service account for Workload Identity binding"
  type        = string
  default     = "app-sa"
}
