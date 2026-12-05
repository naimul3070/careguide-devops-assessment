variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project resource naming prefix"
  type        = string
  default     = "careguide"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Existing AWS EC2 key pair name"
  type        = string
}

variable "ssh_allowed_cidrs" {
  description = "Trusted public CIDR ranges for SSH access"
  type        = list(string)

  validation {
    condition = alltrue([
      for cidr in var.ssh_allowed_cidrs : cidr != "0.0.0.0/0"
    ])
    error_message = "SSH must not be exposed to the entire internet."
  }
}

variable "tags" {
  description = "Common AWS resource tags"
  type        = map(string)
  default = {
    Project     = "CareGuide"
    ManagedBy   = "Terraform"
    Environment = "dev"
  }
}
