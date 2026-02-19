/**
 * Cloud SQL Module
 * Deploys Cloud SQL PostgreSQL with high availability, automated backups,
 * private networking, and read replicas for production workloads.
 */

resource "google_sql_database_instance" "primary" {
  name                = "${var.environment}-postgres-primary"
  project             = var.project_id
  region              = var.region
  database_version    = "POSTGRES_15"
  deletion_protection = var.environment == "prod" ? true : false

  settings {
    tier              = var.db_tier
    availability_type = var.environment == "prod" ? "REGIONAL" : "ZONAL"
    disk_size         = var.disk_size_gb
    disk_type         = "PD_SSD"
    disk_autoresize   = true

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.vpc_id
    }

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
      start_time                     = "03:00"
      transaction_log_retention_days = 7

      backup_retention_settings {
        retained_backups = var.environment == "prod" ? 30 : 7
      }
    }

    maintenance_window {
      day          = 7 # Sunday
      hour         = 3
      update_track = "stable"
    }

    insights_config {
      query_insights_enabled  = true
      query_plans_per_minute  = 5
      query_string_length     = 1024
      record_application_tags = true
      record_client_address   = false
    }

    database_flags {
      name  = "log_min_duration_statement"
      value = "1000" # Log queries over 1 second
    }

    database_flags {
      name  = "max_connections"
      value = "200"
    }

    user_labels = {
      environment = var.environment
      managed_by  = "terraform"
    }
  }

  depends_on = [var.private_vpc_connection]
}

# Application database
resource "google_sql_database" "app_db" {
  name     = "${var.environment}_app"
  project  = var.project_id
  instance = google_sql_database_instance.primary.name
}

# Application user
resource "google_sql_user" "app_user" {
  name     = "app_user"
  project  = var.project_id
  instance = google_sql_database_instance.primary.name
  password = var.db_password
}

# Read replica (production only)
resource "google_sql_database_instance" "read_replica" {
  count                = var.environment == "prod" ? 1 : 0
  name                 = "${var.environment}-postgres-replica"
  project              = var.project_id
  region               = var.region
  database_version     = "POSTGRES_15"
  master_instance_name = google_sql_database_instance.primary.name

  replica_configuration {
    failover_target = false
  }

  settings {
    tier            = var.db_tier
    disk_size       = var.disk_size_gb
    disk_type       = "PD_SSD"
    disk_autoresize = true

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.vpc_id
    }

    user_labels = {
      environment = var.environment
      managed_by  = "terraform"
      role        = "read-replica"
    }
  }
}
