output "notification_channel_id" {
  description = "ID of the email notification channel"
  value       = google_monitoring_notification_channel.email.id
}

output "uptime_check_id" {
  description = "ID of the application uptime check"
  value       = google_monitoring_uptime_check_config.app_health.id
}
