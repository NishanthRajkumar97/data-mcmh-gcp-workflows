# =============================================================================
# Option A: Flat Workflows + Shared Terraform
# Each workflow has an explicit resource block + a corresponding scheduler job.
# =============================================================================

# --- Inbound: Ad Platform Load ---

resource "google_workflows_workflow" "inbound_ad_platform_load" {
  name            = "inbound-ad-platform-load"
  region          = var.region
  project         = var.project_id
  description     = "Inbound ETL: Load ad platform data from GCS landing to BigQuery raw and curated layers"
  service_account = var.service_account_email
  source_contents = file("${path.module}/../workflows/inbound-ad-platform-load/workflow.yaml")

  labels = {
    env       = var.environment
    direction = "inbound"
    domain    = "ad-platform"
  }
}

resource "google_cloud_scheduler_job" "inbound_ad_platform_load" {
  name      = "trigger-inbound-ad-platform-load"
  region    = var.region
  project   = var.project_id
  schedule  = "0 6 * * *" # 6:00 AM daily
  time_zone = "America/Chicago"
  paused    = var.schedules_paused

  http_target {
    uri         = "https://workflowexecutions.googleapis.com/v1/${google_workflows_workflow.inbound_ad_platform_load.id}/executions"
    http_method = "POST"
    body        = base64encode(jsonencode({ argument = "{}" }))

    oauth_token {
      service_account_email = var.scheduler_service_account_email
    }
  }
}

# --- Outbound: Audience Export ---

resource "google_workflows_workflow" "outbound_audience_export" {
  name            = "outbound-audience-export"
  region          = var.region
  project         = var.project_id
  description     = "Outbound ETL: Extract audience segments from BigQuery and push to marketing channels"
  service_account = var.service_account_email
  source_contents = file("${path.module}/../workflows/outbound-audience-export/workflow.yaml")

  labels = {
    env       = var.environment
    direction = "outbound"
    domain    = "audience"
  }
}

resource "google_cloud_scheduler_job" "outbound_audience_export" {
  name      = "trigger-outbound-audience-export"
  region    = var.region
  project   = var.project_id
  schedule  = "0 18 * * *" # 6:00 PM daily
  time_zone = "America/Chicago"
  paused    = var.schedules_paused

  http_target {
    uri         = "https://workflowexecutions.googleapis.com/v1/${google_workflows_workflow.outbound_audience_export.id}/executions"
    http_method = "POST"
    body        = base64encode(jsonencode({ argument = "{}" }))

    oauth_token {
      service_account_email = var.scheduler_service_account_email
    }
  }
}

