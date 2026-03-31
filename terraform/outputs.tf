output "workflow_ids" {
  description = "Map of workflow names to their full resource IDs"
  value = {
    inbound_ad_platform_load = google_workflows_workflow.inbound_ad_platform_load.id
    outbound_audience_export = google_workflows_workflow.outbound_audience_export.id
  }
}

output "scheduler_job_ids" {
  description = "Map of scheduler job names to their full resource IDs"
  value = {
    inbound_ad_platform_load = google_cloud_scheduler_job.inbound_ad_platform_load.id
    outbound_audience_export = google_cloud_scheduler_job.outbound_audience_export.id
  }
}

