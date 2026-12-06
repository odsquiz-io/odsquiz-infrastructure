# Each API repository deploys its image to the Cloud Run service of the same name from GitHub Actions,
# so Terraform ignores the image those deploys set (see the services' lifecycle blocks).
locals {
  deployed_services = {
    auth        = google_cloud_run_v2_service.auth
    initiatives = google_cloud_run_v2_service.initiatives
    quiz        = google_cloud_run_v2_service.quiz
    admin       = google_cloud_run_v2_service.admin
  }
}

resource "google_service_account" "github_deployer" {
  project      = var.project
  account_id   = var.github_deployer_account_id
  display_name = "ODS Quiz deploys from GitHub Actions"
}

# Only workflows running on the default branch of each API repository can act as the deployer.
resource "google_service_account_iam_member" "github_deployer_workload_identity" {
  for_each = local.deployed_services

  service_account_id = google_service_account.github_deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/projects/${data.google_project.current.number}/locations/global/workloadIdentityPools/${var.github_workload_identity_pool}/subject/${var.github_subject_prefixes[each.key]}:ref:refs/heads/main"
}

resource "google_cloud_run_v2_service_iam_member" "github_deployer" {
  for_each = local.deployed_services

  project  = var.project
  location = each.value.location
  name     = each.value.name
  role     = "roles/run.developer"
  member   = "serviceAccount:${google_service_account.github_deployer.email}"
}

# A new revision runs as the services' account, so the deployer must be allowed to act as it.
resource "google_service_account_iam_member" "github_deployer_acts_as_cloud_run" {
  service_account_id = "projects/${var.project}/serviceAccounts/${var.cloud_run_service_account}"
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.github_deployer.email}"
}

# Cloud Run only deploys an image that the deploying account itself can read.
resource "google_artifact_registry_repository_iam_member" "github_deployer_reader" {
  project    = var.project
  location   = var.region
  repository = var.artifact_registry_repository
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.github_deployer.email}"
}
