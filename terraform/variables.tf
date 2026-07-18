variable "region" {
  description = "AWS region for the landing zone"
  type        = string
  default     = "us-west-2"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Short project name used in resource naming"
  type        = string
  default     = "landingzone"
}

variable "owner_tag" {
  description = "Owner tag applied to all resources"
  type        = string
  default     = "louis-oduro-sarpong"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDRs for the public subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDRs for the private subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to reach the bastion SG on port 22. Set to your home IP /32."
  type        = string
  # Override in terraform.tfvars; default deliberately invalid to force a choice
  default = "0.0.0.0/32"
}

variable "cloudtrail_log_retention_days" {
  description = "Retention for CloudWatch CloudTrail log group"
  type        = number
  default     = 365
}

variable "force_destroy_log_buckets" {
  description = "If true, terraform destroy will empty and delete log buckets even when they contain objects. Set to true for sandbox/demo, false for production."
  type        = bool
  default     = false
}
