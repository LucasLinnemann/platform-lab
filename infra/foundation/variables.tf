variable "budget_name" {
  description = "Name of the monthly cost budget."
  type        = string
}

variable "budget_emails" {
  description = "Addresses that get the budget alerts."
  type        = list(string)
}

variable "github_subject" {
  description = "The GitHub Actions OIDC subject allowed to assume the ECR push role, for example repo:OWNER/REPO:ref:refs/heads/main."
  type        = string
}
