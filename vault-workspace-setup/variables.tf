variable "tfc_token" {}
variable "tfc_organization" {}
variable "vcs_repo_identifier" {}
variable "vcs_branch" {}
variable "tfc_oauth_token_id" {}
variable "tfc_agent_pool_id" {}
variable "workspace_exists" {
  type        = bool
  default     = false
  description = "Set to true if the workspace already exists in TFC"
}
