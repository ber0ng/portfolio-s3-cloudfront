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

variable "github_sub_prefix" {
  description = <<-EOT
    The repo's OIDC subject prefix when GitHub immutable subjects are on (they include owner and repo IDs).
    Find it with: gh api repos/OWNER/REPO/actions/oidc/customization/sub  (field sub_claim_prefix).
    Leave empty if the repo uses the classic repo:OWNER/REPO format.
  EOT
  type        = string
  default     = "repo:ber0ng@61674678/portfolio-s3-cloudfront@1491390119"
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
