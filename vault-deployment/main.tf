terraform {
  required_version = ">= 1.5.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
  }
}

# Variables for Vault and cluster details
variable "cluster_endpoint" {}
variable "cluster_ca_cert" {}
variable "token" {}
variable "namespace" {
  default = "vault"
}

# Kubernetes Provider (no ~/.kube/config needed)
#provider "kubernetes" {
#  host                   = var.cluster_endpoint
#  cluster_ca_certificate = base64decode(var.cluster_ca_cert)
#  token                  = var.token
#}

# Helm Provider
#provider "helm" {
#  kubernetes {
#    host                   = var.cluster_endpoint
#    cluster_ca_certificate = base64decode(var.cluster_ca_cert)
#    token                  = var.token
#  }
#}
data "terraform_remote_state" "aks" {
  backend = "remote"
  config = {
    organization = "murugan_v"
    workspaces = {
      name = "my-aks-workspace"
    }
  }
}

provider "kubernetes" {
  host                   = data.terraform_remote_state.aks.outputs.cluster_endpoint
  client_certificate     = base64decode(data.terraform_remote_state.aks.outputs.client_certificate)
  client_key             = base64decode(data.terraform_remote_state.aks.outputs.client_key)
  cluster_ca_certificate = base64decode(data.terraform_remote_state.aks.outputs.cluster_ca_cert)
}

provider "helm" {
  kubernetes {
    host                   = data.terraform_remote_state.aks.outputs.cluster_endpoint
    client_certificate     = base64decode(data.terraform_remote_state.aks.outputs.client_certificate)
    client_key             = base64decode(data.terraform_remote_state.aks.outputs.client_key)
    cluster_ca_certificate = base64decode(data.terraform_remote_state.aks.outputs.cluster_ca_cert)
  }
}



# Create namespace for Vault
resource "kubernetes_namespace" "vault" {
  metadata {
    name = var.namespace
  }
  depends_on = [data.terraform_remote_state.aks]
}

# Vault Helm Release
resource "helm_release" "vault" {
  name       = "vault"
  repository = "https://helm.releases.hashicorp.com"
  chart      = "vault"
  namespace  = kubernetes_namespace.vault.metadata[0].name
  version    = "0.28.1" # match your desired Vault chart version

  set {
    name  = "server.prod.enabled"
    value = "false" # Dev mode (for testing), set to false in production
  }

  set {
    name  = "server.dataStorage.enabled"
    value = "true" # Disable PVC for dev mode, enable for prod
  }
}
