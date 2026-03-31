# =============================================================================
# Option C: Dynamic Discovery
# Terraform auto-discovers workflows from the filesystem using fileset()
# and creates resources dynamically via for_each.
#
# To add a new workflow, simply:
#   1. Create a folder under workflows/<workflow-name>/
#   2. Add workflow.yaml (the workflow definition)
#   3. Add config.yaml (metadata: name, description, labels, schedule)
#   4. Commit and merge — Terraform will auto-discover and deploy it.
# =============================================================================

locals {
  # Discover all workflow directories that contain a config.yaml
  workflow_dirs = toset([
    for f in fileset("${path.module}/../workflows", "*/config.yaml") :
    dirname(f)
  ])

  # Parse each config.yaml into a structured map
  workflows = {
    for dir in local.workflow_dirs :
    dir => yamldecode(file("${path.module}/../workflows/${dir}/config.yaml"))
  }
}

# --- Cloud Workflows ---

resource "google_workflows_workflow" "this" {
  for_each = local.workflows

  name            = each.value.name
  region          = var.region
  project         = var.project_id
  description     = lookup(each.value, "description", "")
  service_account = var.service_account_email
  source_contents = file("${path.module}/../workflows/${each.key}/workflow.yaml")

  labels = merge(
    {
      env     = var.environment
      managed = "terraform"
    },
    lookup(each.value, "labels", {})
  )
}

# --- Cloud Scheduler Jobs ---

resource "google_cloud_scheduler_job" "this" {
  for_each = local.workflows

  name      = "trigger-${each.value.name}"
  region    = var.region
  project   = var.project_id
  schedule  = each.value.schedule.cron
  time_zone = lookup(each.value.schedule, "timezone", "America/Chicago")
  paused    = var.schedules_paused

  http_target {
    uri         = "https://workflowexecutions.googleapis.com/v1/${google_workflows_workflow.this[each.key].id}/executions"
    http_method = "POST"
    body        = base64encode(jsonencode({ argument = "{}" }))

    oauth_token {
      service_account_email = var.scheduler_service_account_email
    }
  }
}

