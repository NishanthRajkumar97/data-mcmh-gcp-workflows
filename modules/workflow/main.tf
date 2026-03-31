# =============================================================================
# Shared Module: workflow
# Deploys a Cloud Workflow + Cloud Scheduler job pair.
# Called once per workflow from each environment root.
# =============================================================================

resource "google_workflows_workflow" "this" {
  name            = var.workflow_name
  region          = var.region
  project         = var.project_id
  description     = var.description
  service_account = var.service_account_email
  source_contents = file(var.workflow_source_path)

  labels = merge(
    {
      env       = var.environment
      managed   = "terraform"
    },
    var.labels
  )
}

resource "google_cloud_scheduler_job" "this" {
  name      = "trigger-${var.workflow_name}"
  region    = var.region
  project   = var.project_id
  schedule  = var.schedule_cron
  time_zone = var.schedule_timezone
  paused    = var.schedules_paused

  http_target {
    uri         = "https://workflowexecutions.googleapis.com/v1/${google_workflows_workflow.this.id}/executions"
    http_method = "POST"
    body        = base64encode(jsonencode({ argument = "{}" }))

    oauth_token {
      service_account_email = var.scheduler_service_account_email
    }
  }
}

