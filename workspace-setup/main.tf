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

