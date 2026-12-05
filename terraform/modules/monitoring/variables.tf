variable "project_name" {
  description = "Project name"
  type        = string
}

variable "instance_id" {
  description = "EC2 instance ID to monitor"
  type        = string
}

variable "aws_region" {
  description = "AWS region used by the dashboard"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention period"
  type        = number
  default     = 30
}

variable "cpu_alarm_threshold" {
  description = "CPU utilization alarm threshold"
  type        = number
  default     = 80
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
