output "workflow_ids" {
  description = "Map of workflow directory names to their full resource IDs"
  value = {
    for k, v in google_workflows_workflow.this : k => v.id
  }
}

output "scheduler_job_ids" {
  description = "Map of workflow directory names to their scheduler job resource IDs"
  value = {
    for k, v in google_cloud_scheduler_job.this : k => v.id
  }
}

output "discovered_workflows" {
  description = "List of workflow directories that were auto-discovered"
  value       = keys(local.workflows)
}

