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


# Try to get the workspace if it already exists
data "tfe_workspace" "existing" {
  count        = var.workspace_exists ? 1 : 0
  name         = "vault-workspace"
  organization = var.tfc_organization
}

# Create a new workspace only if it doesn't exist
resource "tfe_workspace" "vault" {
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
    data.tfe_workspace.existing[0].id,
    tfe_workspace.vault[0].id
  )
}

# Update agent pool for the workspace
resource "tfe_workspace_settings" "agent_pool" {
  workspace_id  = local.workspace_id
  execution_mode = "agent"
  agent_pool_id = var.tfc_agent_pool_id
}

# --- New part: Pull AKS outputs from another workspace ---
#data "tfe_outputs" "aks" {
#  organization = var.tfc_organization
#  workspace    = "my-aks-workspace" # <- replace with your AKS workspace name
#}
data "terraform_remote_state" "aks" {
  backend = "remote"
  config = {
    organization = "murugan_v"
    workspaces = {
      name = "my-aks-workspace" # <-- This is your aks-deployment workspace
    }
  }
}

provider "kubernetes" {
  host                   = data.tfe_outputs.aks.values["host"]
  client_certificate     = base64decode(data.tfe_outputs.aks.values["client_certificate"])
  client_key             = base64decode(data.tfe_outputs.aks.values["client_key"])
  cluster_ca_certificate = base64decode(data.tfe_outputs.aks.values["cluster_ca_certificate"])
}