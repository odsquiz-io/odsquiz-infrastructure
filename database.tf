# The roles are created with SQL: users created by the Cloud SQL API receive cloudsqlsuperuser, which
# would reach every schema.
locals {
  service_databases = {
    auth        = { role = "odsquiz_auth", password_secret = "AUTH_DB_PASSWORD" }
    initiatives = { role = "odsquiz_initiatives", password_secret = "INITIATIVES_DB_PASSWORD" }
    quiz        = { role = "odsquiz_quiz", password_secret = "QUIZ_DB_PASSWORD" }
    admin       = { role = "odsquiz_admin", password_secret = "ADMIN_DB_PASSWORD" }
  }
}

resource "google_sql_database_instance" "main" {
  name                = var.sql_instance_name
  region              = var.region
  database_version    = "POSTGRES_16"
  deletion_protection = true

  settings {
    edition           = "ENTERPRISE"
    tier              = "db-f1-micro"
    availability_type = "ZONAL"
    disk_type         = "PD_HDD"
    disk_size         = 10

    backup_configuration {
      enabled                        = true
      start_time                     = "06:00"
      point_in_time_recovery_enabled = true
      transaction_log_retention_days = 7
      backup_retention_settings {
        retained_backups = 7
        retention_unit   = "COUNT"
      }
    }

    ip_configuration {
      ipv4_enabled = true
    }

    database_flags {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }

    database_flags {
      name  = "log_connections"
      value = "on"
    }

    database_flags {
      name  = "log_disconnections"
      value = "on"
    }
  }

  timeouts {
    create = "30m"
  }

  depends_on = [google_project_service.sqladmin]
}

resource "google_sql_database" "app" {
  name     = var.db_name
  instance = google_sql_database_instance.main.name
}

resource "google_sql_user" "app" {
  name     = data.google_secret_manager_secret_version.db_user.secret_data
  instance = google_sql_database_instance.main.name
  password = data.google_secret_manager_secret_version.db_password.secret_data
}

resource "google_sql_user" "db_reader" {
  name            = "${var.db_reader_account_id}@${var.project}.iam"
  instance        = google_sql_database_instance.main.name
  type            = "CLOUD_IAM_SERVICE_ACCOUNT"
  deletion_policy = "ABANDON"
}