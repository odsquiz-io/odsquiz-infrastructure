variable "project" {
  description = "GCP project ID where the resources will be created."
  type        = string
  default     = "odsquiz-dev"
}

variable "region" {
  description = "Default region for Cloud Run and Cloud SQL resources."
  type        = string
  default     = "us-central1"
}

variable "auth_service_name" {
  description = "Cloud Run service name for the auth API."
  type        = string
  default     = "odsquiz-auth"
}

variable "initiatives_service_name" {
  description = "Cloud Run service name for the initiatives API."
  type        = string
  default     = "odsquiz-initiatives"
}

variable "quiz_service_name" {
  description = "Cloud Run service name for the quiz API."
  type        = string
  default     = "odsquiz-quiz"
}

variable "admin_service_name" {
  description = "Cloud Run service name for the admin API."
  type        = string
  default     = "odsquiz-admin"
}

variable "auth_image" {
  description = "Container image for the auth service."
  type        = string
  default     = "us-central1-docker.pkg.dev/odsquiz-dev/odsquiz/odsquiz-auth:latest"
}

variable "initiatives_image" {
  description = "Container image for the initiatives service."
  type        = string
  default     = "us-central1-docker.pkg.dev/odsquiz-dev/odsquiz/odsquiz-initiatives:latest"
}

variable "quiz_image" {
  description = "Container image for the quiz service."
  type        = string
  default     = "us-central1-docker.pkg.dev/odsquiz-dev/odsquiz/odsquiz-quiz:latest"
}

variable "admin_image" {
  description = "Container image for the admin service."
  type        = string
  default     = "us-central1-docker.pkg.dev/odsquiz-dev/odsquiz/odsquiz-admin:latest"
}

variable "cloud_run_service_account" {
  description = "Service account used by the Cloud Run services."
  type        = string
  default     = "applications-sa@odsquiz-dev.iam.gserviceaccount.com"
}

variable "sql_instance_name" {
  description = "Cloud SQL instance name."
  type        = string
  default     = "odsquiz-dev-db"
}

variable "db_name" {
  description = "Default database name inside the Cloud SQL instance."
  type        = string
  default     = "odsquiz"
}

variable "db_reader_account_id" {
  description = "Account ID of the service account the controller impersonates for read-only database access."
  type        = string
  default     = "odsquiz-db-reader"
}

variable "artifact_registry_repository" {
  description = "Artifact Registry repository, created outside Terraform, that holds the API images."
  type        = string
  default     = "odsquiz"
}

variable "github_deployer_account_id" {
  description = "Account ID of the service account GitHub Actions uses to deploy the API images."
  type        = string
  default     = "github-deployer"
}

variable "github_subject_prefixes" {
  description = "Prefix of the GitHub Actions OIDC subject of each API repository, keyed like local.deployed_services, as `gh api repos/<owner>/<repo>/actions/oidc/customization/sub` reports in sub_claim_prefix. Repositories with immutable subjects include the owner and repository ids."
  type        = map(string)
  default = {
    auth        = "repo:odsquiz-io/odsquiz-auth"
    initiatives = "repo:odsquiz-io/odsquiz-initiatives"
    quiz        = "repo:odsquiz-io@299703471/odsquiz-quiz@1351955637"
    admin       = "repo:odsquiz-io@299703471/odsquiz-admin@1424007544"
  }
}

variable "github_workload_identity_pool" {
  description = "ID of the Workload Identity pool that trusts GitHub Actions, created outside Terraform."
  type        = string
  default     = "github"
}

variable "db_user" {
  description = "Name of the Secret Manager secret that stores the administrative database username; the APIs use their own roles."
  type        = string
  default     = "DB_USER"
}

variable "db_password" {
  description = "Name of the Secret Manager secret that stores the administrative database password."
  type        = string
  default     = "DB_PASSWORD"
}

variable "jwt_secret" {
  description = "Name of the Secret Manager secret that stores the JWT signing secret."
  type        = string
  default     = "JWT_SECRET"
}

variable "origin_token" {
  description = "Name of the Secret Manager secret that stores the token the Worker sends to the APIs."
  type        = string
  default     = "ORIGIN_TOKEN"
}

variable "service_token" {
  description = "Name of the Secret Manager secret that stores the token the APIs send to each other's internal routes."
  type        = string
  default     = "SERVICE_TOKEN"
}

variable "frontend_origin" {
  description = "Public HTTPS URL of the frontend deployment on Vercel, used as the Worker origin for non-API paths."
  type        = string
}

variable "custom_domains" {
  description = "Domain names routed to the services by the Cloudflare Worker."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for domain in var.custom_domains : length(trimspace(domain)) > 0])
    error_message = "custom_domains must contain only non-empty domain names."
  }
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID that contains custom_domains. Leave null to manage DNS outside Terraform."
  type        = string
  default     = "f9beaa8c263a4c96fea2ce76de1093f2"
  nullable    = true
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID that owns the router Worker. Leave null to manage routing outside Terraform."
  type        = string
  default     = "9d8869d791859b5551bb3d83fa91b8ae"
  nullable    = true
}
