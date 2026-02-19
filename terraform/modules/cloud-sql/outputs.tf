output "instance_name" {
  description = "Cloud SQL instance name"
  value       = google_sql_database_instance.primary.name
}

output "connection_name" {
  description = "Cloud SQL connection name for proxy"
  value       = google_sql_database_instance.primary.connection_name
}

output "private_ip" {
  description = "Private IP address of the instance"
  value       = google_sql_database_instance.primary.private_ip_address
}

output "database_name" {
  description = "Name of the application database"
  value       = google_sql_database.app_db.name
}
