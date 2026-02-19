variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-west2"
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "bucket_name" {
  description = "Base name for the bucket"
  type        = string
}

variable "storage_class" {
  description = "Storage class (STANDARD, NEARLINE, COLDLINE, ARCHIVE)"
  type        = string
  default     = "STANDARD"
}

variable "versioning_enabled" {
  description = "Enable object versioning"
  type        = bool
  default     = true
}

variable "lifecycle_age_days" {
  description = "Days before transitioning to NEARLINE"
  type        = number
  default     = 90
}

variable "delete_age_days" {
  description = "Days before deleting objects"
  type        = number
  default     = 365
}

variable "kms_key_name" {
  description = "KMS key for bucket encryption"
  type        = string
  default     = null
}

variable "viewer_members" {
  description = "List of members with viewer access"
  type        = list(string)
  default     = []
}

variable "admin_members" {
  description = "List of members with admin access"
  type        = list(string)
  default     = []
}
