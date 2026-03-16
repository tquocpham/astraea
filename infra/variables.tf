variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "S3 bucket name for the website (must be globally unique)"
  type        = string
}

variable "domain_name" {
  description = "Custom domain name (e.g. example.com). Leave empty to use the CloudFront URL."
  type        = string
  default     = ""
}

variable "project_tag" {
  description = "Tag to identify this project's resources for budget scoping (e.g. 'personal-website')"
  type        = string
  default     = "personal-website"
}

variable "alert_email" {
  description = "Email address to notify when budget thresholds are hit"
  type        = string
}

variable "monthly_budget_usd" {
  description = "Monthly spend limit in USD — CloudFront is disabled at 100% of this amount"
  type        = string
  default     = "5"
}
