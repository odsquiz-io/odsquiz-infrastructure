resource "google_service_account" "db_exporter" {
  project      = var.project
  account_id   = "odsquiz-db-exporter"
  display_name = "ODS Quiz scheduled database export"
}

resource "google_project_iam_custom_role" "db_exporter" {
  project     = var.project
  role_id     = "odsquizDbExporter"
  title       = "ODS Quiz database exporter"
  permissions = ["cloudsql.instances.export", "cloudsql.instances.get"]
}

resource "google_project_iam_member" "db_exporter" {
  project = var.project
  role    = google_project_iam_custom_role.db_exporter.name
  member  = "serviceAccount:${google_service_account.db_exporter.email}"
}

resource "google_cloud_scheduler_job" "db_export" {
  name      = "odsquiz-db-export"
  region    = var.region
  schedule  = "0 2 * * *"
  time_zone = "America/Sao_Paulo"

  retry_config {
    retry_count          = 3
    min_backoff_duration = "300s"
  }

  http_target {
    http_method = "POST"
    uri         = "https://sqladmin.googleapis.com/v1/projects/${var.project}/instances/${google_sql_database_instance.main.name}/export"
    headers     = { "Content-Type" = "application/json" }
    body = base64encode(jsonencode({
      exportContext = {
        fileType  = "SQL"
        uri       = "gs://${google_storage_bucket.db_exports.name}/${var.db_name}.sql.gz"
        databases = [var.db_name]
      }
    }))

    oauth_token {
      service_account_email = google_service_account.db_exporter.email
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }

  depends_on = [google_project_service.cloudscheduler, google_project_iam_member.db_exporter]
}

resource "google_monitoring_notification_channel" "privacy_email" {
  display_name = "privacidade@odsquiz.com"
  type         = "email"
  labels = {
    email_address = "privacidade@odsquiz.com"
  }
}

resource "google_monitoring_alert_policy" "database_backup_failure" {
  display_name = "Database backup or export failed"
  combiner     = "OR"

  conditions {
    display_name = "Failed backup, export or scheduler run"
    condition_matched_log {
      filter = <<-EOT
        (resource.type="cloud_scheduler_job" AND severity>=ERROR) OR
        (resource.type="cloudsql_database" AND logName:"cloudaudit.googleapis.com" AND
         (severity>=ERROR OR protoPayload.metadata.windowStatus="STATUS_FAILED" OR protoPayload.metadata.windowStatus="STATUS_ATTEMPT_FAILED"))
      EOT
    }
  }

  alert_strategy {
    notification_rate_limit {
      period = "3600s"
    }
    auto_close = "604800s"
  }

  notification_channels = [google_monitoring_notification_channel.privacy_email.name]

  documentation {
    content = "A Cloud SQL backup, the daily export or its Cloud Scheduler run failed. Check Logs Explorer for the entry that matched."
  }
}
