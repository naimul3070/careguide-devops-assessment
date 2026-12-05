variable "repository_name" {
  description = "Name of the ECR repository"
  type        = string
  default     = "careguide-api"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
