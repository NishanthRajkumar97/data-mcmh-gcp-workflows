output "workflow_id" {
  description = "Full resource ID of the deployed workflow"
  value       = google_workflows_workflow.this.id
}

output "workflow_name" {
  description = "Name of the deployed workflow"
  value       = google_workflows_workflow.this.name
}

output "scheduler_job_id" {
  description = "Full resource ID of the Cloud Scheduler job"
  value       = google_cloud_scheduler_job.this.id
}

output "scheduler_job_name" {
  description = "Name of the Cloud Scheduler job"
  value       = google_cloud_scheduler_job.this.name
}

