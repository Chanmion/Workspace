terraform {
  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.54.0"
    }
  }
}

provider "tfe" {
  token = var.tfc_token
}

variable "workspace_exists" {
  type        = bool
  default     = false
  description = "Set to true if the workspace already exists in TFC"
}

# Try to get the workspace if it already exists
data "tfe_workspace" "existing" {
  count        = var.workspace_exists ? 1 : 0
  name         = "vault-workspace"
  organization = var.tfc_organization
}

# Create a new workspace only if it doesn't exist
resource "tfe_workspace" "aks" {
  #count        = try(length(data.tfe_workspace.existing.id), 0) > 0 ? 0 : 1
  count        = var.workspace_exists ? 0 : 1
  name         = "vault-workspace"
  organization = var.tfc_organization
  working_directory = "vault-deployment"

  vcs_repo {
    identifier     = var.vcs_repo_identifier
    branch         = var.vcs_branch
    oauth_token_id = var.tfc_oauth_token_id
  }
}

# Use the ID from either the existing or newly created workspace
locals {
  workspace_id = try(
    data.tfe_workspace.existing.id,
    tfe_workspace.aks[0].id
  )
}

# Update agent pool for the workspace
resource "tfe_workspace_settings" "agent_pool" {
  workspace_id  = local.workspace_id
  execution_mode = "agent"
  agent_pool_id = var.tfc_agent_pool_id
}
