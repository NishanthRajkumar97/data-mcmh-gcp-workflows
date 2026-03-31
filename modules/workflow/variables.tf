variable "workflow_name" {
  description = "Name of the Cloud Workflow"
  type        = string
}

variable "description" {
  description = "Description of the workflow"
  type        = string
  default     = ""
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, stage, prod)"
  type        = string
}

variable "service_account_email" {
  description = "Service account for workflow execution"
  type        = string
}

variable "scheduler_service_account_email" {
  description = "Service account for Cloud Scheduler to invoke workflows"
  type        = string
}

variable "workflow_source_path" {
  description = "Absolute or relative path to the workflow YAML file"
  type        = string
}

variable "schedule_cron" {
  description = "Cron expression for Cloud Scheduler"
  type        = string
}

variable "schedule_timezone" {
  description = "Timezone for the cron schedule"
  type        = string
  default     = "America/Chicago"
}

variable "schedules_paused" {
  description = "Whether the scheduler job is paused"
  type        = bool
  default     = true
}

variable "labels" {
  description = "Additional labels to apply to the workflow"
  type        = map(string)
  default     = {}
}

