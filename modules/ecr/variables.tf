variable "ecr_name" {
  description = "Name of the private ECR repository."
  type        = string
}

variable "scan_on_push" {
  description = "Whether ECR scans images when they are pushed."
  type        = bool
  default     = true
}
