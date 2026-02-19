/**
 * IAM Module
 * Creates service accounts, custom roles, and Workload Identity bindings
 * following the principle of least privilege.
 */

# Application service account
resource "google_service_account" "app_sa" {
  account_id   = "${var.environment}-app-sa"
  display_name = "${var.environment} Application Service Account"
  project      = var.project_id
}

# CI/CD service account
resource "google_service_account" "cicd_sa" {
  account_id   = "${var.environment}-cicd-sa"
  display_name = "${var.environment} CI/CD Service Account"
  project      = var.project_id
}

# Monitoring service account
resource "google_service_account" "monitoring_sa" {
  account_id   = "${var.environment}-monitoring-sa"
  display_name = "${var.environment} Monitoring Service Account"
  project      = var.project_id
}

# Custom role for application workloads
resource "google_project_iam_custom_role" "app_role" {
  role_id     = "${var.environment}_app_role"
  title       = "${var.environment} Application Role"
  description = "Custom role for application workloads with least-privilege access"
  project     = var.project_id

  permissions = [
    "cloudsql.instances.connect",
    "cloudsql.instances.get",
    "storage.buckets.get",
    "storage.objects.get",
    "storage.objects.list",
    "storage.objects.create",
    "secretmanager.versions.access",
    "logging.logEntries.create",
    "monitoring.metricDescriptors.create",
    "monitoring.timeSeries.create",
  ]
}

# Bind app role to app service account
resource "google_project_iam_member" "app_sa_binding" {
  project = var.project_id
  role    = google_project_iam_custom_role.app_role.id
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

# Bind monitoring role
resource "google_project_iam_member" "monitoring_sa_binding" {
  project = var.project_id
  role    = "roles/monitoring.viewer"
  member  = "serviceAccount:${google_service_account.monitoring_sa.email}"
}

# Workload Identity binding — allows K8s service accounts to act as GCP service accounts
resource "google_service_account_iam_member" "workload_identity_app" {
  service_account_id = google_service_account.app_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.k8s_namespace}/${var.k8s_service_account}]"
}

resource "google_service_account_iam_member" "workload_identity_monitoring" {
  service_account_id = google_service_account.monitoring_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[monitoring/prometheus]"
}
