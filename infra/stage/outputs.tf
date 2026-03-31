output "workflow_ids" {
  description = "Map of workflow names to their full resource IDs"
  value = {
    inbound_ad_platform_load = module.inbound_ad_platform_load.workflow_id
    outbound_audience_export = module.outbound_audience_export.workflow_id
  }
}

output "scheduler_job_ids" {
  description = "Map of scheduler job names to their full resource IDs"
  value = {
    inbound_ad_platform_load = module.inbound_ad_platform_load.scheduler_job_id
    outbound_audience_export = module.outbound_audience_export.scheduler_job_id
  }
}

