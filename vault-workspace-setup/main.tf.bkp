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

# Try to get the Vault workspace if it already exists
#data "tfe_workspace" "existing" {
#  name         = "vault-deployment"
#  organization = var.tfc_organization
#}

# Read existing workspace if it exists
data "tfe_workspace" "existing" {
  count        = var.workspace_exists ? 1 : 0
  name         = "vault-deployment"
  organization = var.tfc_organization
}

# Create Vault workspace only if it doesn't exist
#resource "tfe_workspace" "vault" {
#  count             = try(length(data.tfe_workspace.existing.id), 0) > 0 ? 0 : 1
#  name              = "vault-deployment"
#  organization      = var.tfc_organization
#  working_directory = "vault-deployment" # Folder where Vault Terraform code is stored

# Create new workspace if it doesn't exist
resource "tfe_workspace" "vault" {
  count        = var.workspace_exists ? 0 : 1
  name         = "vault-deployment"
  organization = var.tfc_organization
  working_directory = "vault-deployment"


  vcs_repo {
    identifier     = var.vcs_repo_identifier
    branch         = var.vcs_branch
    oauth_token_id = var.tfc_oauth_token_id
  }
}

# Use the ID from either the existing or newly created Vault workspace
locals {
  vault_workspace_id = try(
    data.tfe_workspace.existing.id,
    tfe_workspace.vault[0].id
  )
}

# Assign Agent Pool
resource "tfe_workspace_settings" "vault_agent_pool" {
  workspace_id   = local.vault_workspace_id
  execution_mode = "agent"
  agent_pool_id  = var.tfc_agent_pool_id
}

