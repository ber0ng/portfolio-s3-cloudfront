output "state_bucket" {
  description = "S3 bucket holding Terraform remote state."
  value       = aws_s3_bucket.tfstate.bucket
}

output "github_actions_role_arn" {
  description = "Role ARN for aws-actions/configure-aws-credentials (role-to-assume)."
  value       = aws_iam_role.github_actions.arn
}

output "backend_config" {
  description = "Paste this into the main stack's terraform block."
  value       = <<-EOT
    backend "s3" {
      bucket       = "${aws_s3_bucket.tfstate.bucket}"
      key          = "portfolio/terraform.tfstate"
      region       = "${var.aws_region}"
      encrypt      = true
      use_lockfile = true
    }
  EOT
}
