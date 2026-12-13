variable "state_bucket_name" {
  description = "Globally unique name for the Terraform state bucket."
  type        = string
}

variable "student_slug" {
  description = "Student-specific suffix for resource names in the shared GoIT AWS account."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,30}[a-z0-9]$", var.student_slug))
    error_message = "Use 3 to 32 lowercase letters, digits, or hyphens. Start and end with a letter or digit."
  }
}
