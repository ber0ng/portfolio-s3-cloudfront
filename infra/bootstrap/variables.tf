variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Short name used to prefix resource names."
  type        = string
  default     = "portfolio"
}

variable "github_repo" {
  description = "GitHub repository in owner/name form, allowed to assume the deploy role."
  type        = string
  default     = "ber0ng/portfolio-s3-cloudfront"
}

variable "github_branch" {
  description = "Branch whose workflows may assume the deploy role (pull requests are also allowed, for plans)."
  type        = string
  default     = "main"
}

variable "create_github_oidc_provider" {
  description = "Set to false if the GitHub OIDC provider already exists in this AWS account."
  type        = bool
  default     = true
}
