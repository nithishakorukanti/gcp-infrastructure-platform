/**
 * Monitoring Module
 * Configures uptime checks, alert policies, notification channels,
 * and dashboards via Google Cloud Monitoring.
 */

# Notification channel — email
resource "google_monitoring_notification_channel" "email" {
  display_name = "${var.environment} Email Alerts"
  project      = var.project_id
  type         = "email"

  labels = {
    email_address = var.alert_email
  }
}

# Uptime check for application health endpoint
resource "google_monitoring_uptime_check_config" "app_health" {
  display_name = "${var.environment}-app-health-check"
  project      = var.project_id
  timeout      = "10s"
  period       = "60s"

  http_check {
    path         = "/health"
    port         = 80
    use_ssl      = true
    validate_ssl = true
  }

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = var.app_domain
    }
  }
}

# Alert policy — high error rate
resource "google_monitoring_alert_policy" "high_error_rate" {
  display_name = "${var.environment} High Error Rate"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Error rate exceeds threshold"

    condition_threshold {
      filter          = "resource.type = \"k8s_container\" AND metric.type = \"logging.googleapis.com/log_entry_count\" AND metric.labels.severity = \"ERROR\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.error_rate_threshold

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  alert_strategy {
    auto_close = "1800s"
  }

  documentation {
    content   = "Error rate has exceeded ${var.error_rate_threshold} errors/min in ${var.environment}. Check Cloud Logging for details."
    mime_type = "text/markdown"
  }
}

# Alert policy — GKE node CPU utilisation
resource "google_monitoring_alert_policy" "high_cpu" {
  display_name = "${var.environment} High CPU Utilisation"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "CPU utilisation exceeds 80%"

    condition_threshold {
      filter          = "resource.type = \"k8s_node\" AND metric.type = \"kubernetes.io/node/cpu/allocatable_utilization\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0.8

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  documentation {
    content   = "GKE node CPU utilisation has exceeded 80% in ${var.environment}. Consider scaling the node pool."
    mime_type = "text/markdown"
  }
}

# Alert policy — Cloud SQL high connection count
resource "google_monitoring_alert_policy" "db_connections" {
  display_name = "${var.environment} High DB Connections"
  project      = var.project_id
  combiner     = "OR"

  conditions {
    display_name = "Database connections exceeds 80% of max"

    condition_threshold {
      filter          = "resource.type = \"cloudsql_database\" AND metric.type = \"cloudsql.googleapis.com/database/postgresql/num_backends\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 160

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]

  documentation {
    content   = "Cloud SQL connection count is approaching the maximum in ${var.environment}. Review connection pooling configuration."
    mime_type = "text/markdown"
  }
}
