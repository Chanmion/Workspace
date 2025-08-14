terraform {
  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.54.0"
    }
  }
}

# If workspace already exists
data "tfe_workspace" "existing" {
  count        = var.workspace_exists ? 1 : 0
  name         = "vault"
  organization = var.tfc_organization
}

# If workspace does NOT exist
resource "tfe_workspace" "vault" {
  count        = try(length(data.tfe_workspace.existing.id), 0) > 0 ? 0 : 1
  name         = "vault"
  organization = var.tfc_organization
  working_directory = "vault-deployment"

  vcs_repo {
    identifier     = var.vcs_repo_identifier
    branch         = var.vcs_branch
    oauth_token_id = var.tfc_oauth_token_id
  }
}

# Pick correct workspace ID (existing or new)
locals {
  workspace_id = try(
    data.tfe_workspace.existing.id,
    tfe_workspace.vault[0].id
  )
}


# Set workspace to use agent pool
resource "tfe_workspace_settings" "vault_agent_pool" {
  workspace_id   = local.workspace_id
  execution_mode = "agent"
  agent_pool_id  = var.tfc_agent_pool_id
}

# Output workspace ID
output "tfe_workspace_id" {
  value = local.workspace_id
}
