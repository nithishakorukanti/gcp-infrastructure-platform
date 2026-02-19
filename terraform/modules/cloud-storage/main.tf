/**
 * Cloud Storage Module
 * Manages GCS buckets with lifecycle policies, versioning,
 * encryption, and IAM bindings.
 */

resource "google_storage_bucket" "bucket" {
  name          = "${var.project_id}-${var.environment}-${var.bucket_name}"
  project       = var.project_id
  location      = var.region
  storage_class = var.storage_class
  force_destroy = var.environment != "prod"

  uniform_bucket_level_access = true

  versioning {
    enabled = var.versioning_enabled
  }

  lifecycle_rule {
    condition {
      age = var.lifecycle_age_days
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  lifecycle_rule {
    condition {
      age = var.delete_age_days
    }
    action {
      type = "Delete"
    }
  }

  encryption {
    default_kms_key_name = var.kms_key_name
  }

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "google_storage_bucket_iam_member" "viewer" {
  for_each = toset(var.viewer_members)
  bucket   = google_storage_bucket.bucket.name
  role     = "roles/storage.objectViewer"
  member   = each.value
}

resource "google_storage_bucket_iam_member" "admin" {
  for_each = toset(var.admin_members)
  bucket   = google_storage_bucket.bucket.name
  role     = "roles/storage.objectAdmin"
  member   = each.value
}
