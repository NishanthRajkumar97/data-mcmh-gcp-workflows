# =============================================================================
# Environment Root: STAGE
# Each workflow is instantiated via the shared module.
# =============================================================================

module "inbound_ad_platform_load" {
  source = "../../modules/workflow"

  workflow_name                   = "inbound-ad-platform-load"
  description                     = "Inbound ETL: Load ad platform data from GCS landing to BigQuery raw and curated layers"
  workflow_source_path            = "${path.module}/../../workflows/inbound-ad-platform-load/workflow.yaml"
  region                          = var.region
  project_id                      = var.project_id
  environment                     = var.environment
  service_account_email           = var.service_account_email
  scheduler_service_account_email = var.scheduler_service_account_email
  schedule_cron                   = "0 6 * * *" # 6:00 AM daily
  schedule_timezone               = "America/Chicago"
  schedules_paused                = var.schedules_paused

  labels = {
    direction = "inbound"
    domain    = "ad-platform"
  }
}

module "outbound_audience_export" {
  source = "../../modules/workflow"

  workflow_name                   = "outbound-audience-export"
  description                     = "Outbound ETL: Extract audience segments from BigQuery and push to marketing channels"
  workflow_source_path            = "${path.module}/../../workflows/outbound-audience-export/workflow.yaml"
  region                          = var.region
  project_id                      = var.project_id
  environment                     = var.environment
  service_account_email           = var.service_account_email
  scheduler_service_account_email = var.scheduler_service_account_email
  schedule_cron                   = "0 18 * * *" # 6:00 PM daily
  schedule_timezone               = "America/Chicago"
  schedules_paused                = var.schedules_paused

  labels = {
    direction = "outbound"
    domain    = "audience"
  }
}

