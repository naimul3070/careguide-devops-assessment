variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the security group will be created"
  type        = string
}

variable "ssh_allowed_cidrs" {
  description = "Trusted CIDR ranges allowed to access SSH"
  type        = list(string)

  validation {
    condition = alltrue([
      for cidr in var.ssh_allowed_cidrs : cidr != "0.0.0.0/0"
    ])
    error_message = "SSH must not be exposed to the entire internet."
  }
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
