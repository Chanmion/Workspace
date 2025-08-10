provider "tfe" {
  hostname = "app.terraform.io"
  token    = var.tfc_token
}

resource "tfe_workspace" "aks" {
  name         = "my-aks-workspace"
  organization = var.tfc_organization

  vcs_repo {
    identifier     = var.vcs_repo_identifier
    branch         = var.vcs_branch
    oauth_token_id = var.tfc_oauth_token_id
  }
}

data "tfe_workspace" "aks" {
  name         = "my-aks-workspace"   
  organization = var.tfc_organization        
}

resource "tfe_workspace_settings" "agent_pool" {
  workspace_id = data.tfe_workspace.aks.id
  agent_pool_id = var.tfc.agent_pool_id
}