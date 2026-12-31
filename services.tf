resource "google_project_service" "run" {
  service            = "run.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "sqladmin" {
  service            = "sqladmin.googleapis.com"
  disable_on_destroy = false
}


resource "google_project_service" "cloudscheduler" {
  service            = "cloudscheduler.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "secretmanager" {
  service            = "secretmanager.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "compute" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "dns" {
  service            = "dns.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "storage" {
  service            = "storage.googleapis.com"
  disable_on_destroy = false
}

resource "google_secret_manager_secret" "db_user" {
  secret_id           = var.db_user
  deletion_protection = false

  replication {
    auto {}
  }

  depends_on = [google_project_service.secretmanager]
}

resource "google_secret_manager_secret" "db_password" {
  secret_id           = var.db_password
  deletion_protection = false

  replication {
    auto {}
  }

  depends_on = [google_project_service.secretmanager]
}

resource "google_secret_manager_secret" "jwt_secret" {
  secret_id           = var.jwt_secret
  deletion_protection = false

  replication {
    auto {}
  }

  depends_on = [google_project_service.secretmanager]
}

data "google_secret_manager_secret_version" "db_user" {
  secret = var.db_user

  depends_on = [google_project_service.secretmanager]
}

data "google_secret_manager_secret_version" "db_password" {
  secret = var.db_password

  depends_on = [google_project_service.secretmanager]
}

# The APIs reject requests without this token, so only the Worker reaches them.
resource "random_password" "origin_token" {
  length  = 48
  special = false
}

resource "google_secret_manager_secret" "origin_token" {
  secret_id           = var.origin_token
  deletion_protection = false

  replication {
    auto {}
  }

  depends_on = [google_project_service.secretmanager]
}

resource "google_secret_manager_secret_version" "origin_token" {
  secret      = google_secret_manager_secret.origin_token.id
  secret_data = random_password.origin_token.result
}

# The services accept calls to their internal routes only with this token.
resource "random_password" "service_token" {
  length  = 48
  special = false
}

resource "google_secret_manager_secret" "service_token" {
  secret_id           = var.service_token
  deletion_protection = false

  replication {
    auto {}
  }

  depends_on = [google_project_service.secretmanager]
}

resource "google_secret_manager_secret_version" "service_token" {
  secret      = google_secret_manager_secret.service_token.id
  secret_data = random_password.service_token.result
}

# Each API logs in with its own role, which only reaches its own schema (see sql/service-roles.sql).
resource "random_password" "service_db_password" {
  for_each = local.service_databases

  length  = 48
  special = false
}

resource "google_secret_manager_secret" "service_db_password" {
  for_each = local.service_databases

  secret_id           = each.value.password_secret
  deletion_protection = false

  replication {
    auto {}
  }

  depends_on = [google_project_service.secretmanager]
}

resource "google_secret_manager_secret_version" "service_db_password" {
  for_each = local.service_databases

  secret      = google_secret_manager_secret.service_db_password[each.key].id
  secret_data = random_password.service_db_password[each.key].result
}

resource "google_project_iam_member" "cloud_run_sql_client" {
  project = var.project
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${var.cloud_run_service_account}"
}

resource "google_project_iam_member" "cloud_run_secret_accessor" {
  project = var.project
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${var.cloud_run_service_account}"
}

resource "google_service_account" "db_reader" {
  project      = var.project
  account_id   = var.db_reader_account_id
  display_name = "ODS Quiz database reader"
}

resource "google_project_iam_member" "db_reader_sql_client" {
  project = var.project
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.db_reader.email}"
}

resource "google_project_iam_member" "db_reader_sql_instance_user" {
  project = var.project
  role    = "roles/cloudsql.instanceUser"
  member  = "serviceAccount:${google_service_account.db_reader.email}"
}