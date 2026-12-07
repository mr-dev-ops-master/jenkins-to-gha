variable "github_repo" {
  description = "owner/repo allowed to assume the deploy role, e.g. ifynjoku/jenkins-to-gha"
  type        = string
  default     = "ioc80@yahoo.com/jenkins-to-gha"
}

variable "create_oidc_provider" {
  description = "Set false if the GitHub OIDC provider already exists in this account"
  type        = bool
  default     = true
}
