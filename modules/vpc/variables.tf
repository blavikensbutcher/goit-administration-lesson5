variable "vpc_name" {
  description = "Name used for VPC resource tags."
  type        = string
}

variable "vpc_cidr_block" {
  description = "IPv4 CIDR block of the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Three distinct availability zones, in subnet CIDR order."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 3 && length(distinct(var.availability_zones)) == 3
    error_message = "Specify three distinct availability zones."
  }
}

variable "public_subnets" {
  description = "Three public IPv4 subnet CIDRs, one per availability zone."
  type        = list(string)

  validation {
    condition     = length(var.public_subnets) == 3
    error_message = "Specify three public subnet CIDRs."
  }
}

variable "private_subnets" {
  description = "Three private IPv4 subnet CIDRs, one per availability zone."
  type        = list(string)

  validation {
    condition     = length(var.private_subnets) == 3
    error_message = "Specify three private subnet CIDRs."
  }
}
