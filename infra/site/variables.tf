variable "aws_region" {
  description = "Region for the site bucket."
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Short name used to prefix resource names (must match the bootstrap's project_name)."
  type        = string
  default     = "portfolio"
}

variable "domain_name" {
  description = "Apex domain, hosted on Cloudflare. The site is served on it and on www."
  type        = string
  default     = "veronluceriano.dev"
}
