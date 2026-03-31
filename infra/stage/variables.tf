variable "project_id" {
  description = "GCP project ID for the stage environment"
  type        = string
}

variable "region" {
  description = "GCP region for workflows and scheduler jobs"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "stage"
}

variable "service_account_email" {
  description = "Service account email for workflow execution"
  type        = string
}

variable "scheduler_service_account_email" {
  description = "Service account email for Cloud Scheduler to invoke workflows"
  type        = string
}

variable "schedules_paused" {
  description = "Whether Cloud Scheduler jobs are paused"
  type        = bool
  default     = true
}

