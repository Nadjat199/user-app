variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "user-app"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}
variable "github_owner" {
  type = string
}

variable "github_repository" {
  type    = string
  default = "user-app"
}

variable "existing_oidc_provider_arn" {
  type    = string
  default = null
}