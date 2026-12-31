resource "google_cloud_run_v2_service" "auth" {
  name                 = var.auth_service_name
  location             = var.region
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = true
  deletion_protection  = false

  template {
    service_account = var.cloud_run_service_account

    volumes {
      name = "cloudsql"
      cloud_sql_instance {
        instances = [google_sql_database_instance.main.connection_name]
      }
    }

    containers {
      image = var.auth_image
      ports {
        container_port = 8080
      }
      volume_mounts {
        name       = "cloudsql"
        mount_path = "/cloudsql"
      }
      env {
        name = "JWTSecret"
        value_source {
          secret_key_ref {
            secret  = var.jwt_secret
            version = "latest"
          }
        }
      }
      env {
        name = "ORIGIN_TOKEN"
        value_source {
          secret_key_ref {
            secret  = var.origin_token
            version = "latest"
          }
        }
      }
      env {
        name = "SERVICE_TOKEN"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_token.secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_HOST"
        value = "/cloudsql/${google_sql_database_instance.main.connection_name}"
      }
      env {
        name  = "DB_PORT"
        value = "5432"
      }
      env {
        name  = "DB_USER"
        value = local.service_databases["auth"].role
      }
      env {
        name = "DB_PASSWORD"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_db_password["auth"].secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_NAME"
        value = var.db_name
      }
      env {
        name  = "DB_SSLMODE"
        value = "disable"
      }
      resources {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        cpu_idle = true
      }
    }

    scaling {
      min_instance_count = 0
      max_instance_count = 1
    }
  }

  depends_on = [
    google_project_iam_member.cloud_run_secret_accessor,
    google_project_iam_member.cloud_run_sql_client,
    google_project_service.run,
    # The service runs migrations during startup, so its database and login
    # must exist before Cloud Run creates its first revision.
    google_sql_database.app,
    google_sql_user.app,
    google_secret_manager_secret_version.service_db_password,
    google_secret_manager_secret_version.service_token,
  ]

  # GitHub Actions deploys each new image (see deploy.tf) with gcloud, which also sets client and client_version.
  lifecycle {
    ignore_changes = [scaling, client, client_version, template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_service" "initiatives" {
  name                 = var.initiatives_service_name
  location             = var.region
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = true
  deletion_protection  = false

  template {
    service_account = var.cloud_run_service_account

    volumes {
      name = "cloudsql"
      cloud_sql_instance {
        instances = [google_sql_database_instance.main.connection_name]
      }
    }

    containers {
      image = var.initiatives_image
      ports {
        container_port = 8080
      }
      volume_mounts {
        name       = "cloudsql"
        mount_path = "/cloudsql"
      }
      env {
        name = "JWTSecret"
        value_source {
          secret_key_ref {
            secret  = var.jwt_secret
            version = "latest"
          }
        }
      }
      env {
        name = "ORIGIN_TOKEN"
        value_source {
          secret_key_ref {
            secret  = var.origin_token
            version = "latest"
          }
        }
      }
      env {
        name = "SERVICE_TOKEN"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_token.secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "AUTH_API_URL"
        value = local.worker_origins["AUTH_ORIGIN"]
      }
      env {
        name  = "DB_HOST"
        value = "/cloudsql/${google_sql_database_instance.main.connection_name}"
      }
      env {
        name  = "DB_PORT"
        value = "5432"
      }
      env {
        name  = "DB_USER"
        value = local.service_databases["initiatives"].role
      }
      env {
        name = "DB_PASSWORD"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_db_password["initiatives"].secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_NAME"
        value = var.db_name
      }
      env {
        name  = "DB_SSLMODE"
        value = "disable"
      }
      env {
        name  = "STORAGE_BUCKET"
        value = google_storage_bucket.media.name
      }
      resources {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        cpu_idle = true
      }
    }

    scaling {
      min_instance_count = 0
      max_instance_count = 1
    }
  }

  depends_on = [
    google_project_iam_member.cloud_run_secret_accessor,
    google_project_iam_member.cloud_run_sql_client,
    google_project_service.run,
    # The service runs migrations during startup, so its database and login
    # must exist before Cloud Run creates its first revision.
    google_sql_database.app,
    google_sql_user.app,
    google_secret_manager_secret_version.service_db_password,
    google_secret_manager_secret_version.service_token,
  ]

  # GitHub Actions deploys each new image (see deploy.tf) with gcloud, which also sets client and client_version.
  lifecycle {
    ignore_changes = [scaling, client, client_version, template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_service" "quiz" {
  name                 = var.quiz_service_name
  location             = var.region
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = true
  deletion_protection  = false

  template {
    service_account = var.cloud_run_service_account

    volumes {
      name = "cloudsql"
      cloud_sql_instance {
        instances = [google_sql_database_instance.main.connection_name]
      }
    }

    containers {
      image = var.quiz_image
      ports {
        container_port = 8080
      }
      volume_mounts {
        name       = "cloudsql"
        mount_path = "/cloudsql"
      }
      env {
        name = "JWTSecret"
        value_source {
          secret_key_ref {
            secret  = var.jwt_secret
            version = "latest"
          }
        }
      }
      env {
        name = "ORIGIN_TOKEN"
        value_source {
          secret_key_ref {
            secret  = var.origin_token
            version = "latest"
          }
        }
      }
      env {
        name = "SERVICE_TOKEN"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_token.secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "AUTH_API_URL"
        value = local.worker_origins["AUTH_ORIGIN"]
      }
      env {
        name  = "DB_HOST"
        value = "/cloudsql/${google_sql_database_instance.main.connection_name}"
      }
      env {
        name  = "DB_PORT"
        value = "5432"
      }
      env {
        name  = "DB_USER"
        value = local.service_databases["quiz"].role
      }
      env {
        name = "DB_PASSWORD"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_db_password["quiz"].secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_NAME"
        value = var.db_name
      }
      env {
        name  = "DB_SSLMODE"
        value = "disable"
      }
      resources {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        cpu_idle = true
      }
    }

    scaling {
      min_instance_count = 0
      max_instance_count = 1
    }
  }

  depends_on = [
    google_project_iam_member.cloud_run_secret_accessor,
    google_project_iam_member.cloud_run_sql_client,
    google_project_service.run,
    # The service seeds and migrates quiz tables during startup.
    google_sql_database.app,
    google_sql_user.app,
    google_secret_manager_secret_version.service_db_password,
    google_secret_manager_secret_version.service_token,
  ]

  # GitHub Actions deploys each new image (see deploy.tf) with gcloud, which also sets client and client_version.
  lifecycle {
    ignore_changes = [scaling, client, client_version, template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_service" "admin" {
  name                 = var.admin_service_name
  location             = var.region
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = true
  deletion_protection  = false

  template {
    service_account = var.cloud_run_service_account

    volumes {
      name = "cloudsql"
      cloud_sql_instance {
        instances = [google_sql_database_instance.main.connection_name]
      }
    }

    containers {
      image = var.admin_image
      ports {
        container_port = 8080
      }
      volume_mounts {
        name       = "cloudsql"
        mount_path = "/cloudsql"
      }
      env {
        name = "JWTSecret"
        value_source {
          secret_key_ref {
            secret  = var.jwt_secret
            version = "latest"
          }
        }
      }
      env {
        name = "ORIGIN_TOKEN"
        value_source {
          secret_key_ref {
            secret  = var.origin_token
            version = "latest"
          }
        }
      }
      env {
        name = "SERVICE_TOKEN"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_token.secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "AUTH_API_URL"
        value = local.worker_origins["AUTH_ORIGIN"]
      }
      env {
        name  = "INITIATIVES_API_URL"
        value = local.worker_origins["INITIATIVES_ORIGIN"]
      }
      env {
        name  = "QUIZ_API_URL"
        value = local.worker_origins["QUIZ_ORIGIN"]
      }
      env {
        name  = "DB_HOST"
        value = "/cloudsql/${google_sql_database_instance.main.connection_name}"
      }
      env {
        name  = "DB_PORT"
        value = "5432"
      }
      env {
        name  = "DB_USER"
        value = local.service_databases["admin"].role
      }
      env {
        name = "DB_PASSWORD"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.service_db_password["admin"].secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "DB_NAME"
        value = var.db_name
      }
      env {
        name  = "DB_SSLMODE"
        value = "disable"
      }
      resources {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
        cpu_idle = true
      }
    }

    scaling {
      min_instance_count = 0
      max_instance_count = 1
    }
  }

  depends_on = [
    google_project_iam_member.cloud_run_secret_accessor,
    google_project_iam_member.cloud_run_sql_client,
    google_project_service.run,
    # The service migrates the admin_actions table during startup.
    google_sql_database.app,
    google_sql_user.app,
    google_secret_manager_secret_version.service_db_password,
    google_secret_manager_secret_version.service_token,
  ]

  # GitHub Actions deploys each new image (see deploy.tf) with gcloud, which also sets client and client_version.
  lifecycle {
    ignore_changes = [scaling, client, client_version, template[0].containers[0].image]
  }
}
