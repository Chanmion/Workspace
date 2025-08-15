provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

resource "helm_release" "vault" {
  name       = "vault"
  namespace  = "vault"
  create_namespace = true
  repository = "https://helm.releases.hashicorp.com"
  chart      = "vault"
  version    = "0.29.0" # Check latest version

  values = [
    yamlencode({
      server = {
        ha = {
          enabled = true
          replicas = 3
        }
        ha_storage = {
          raft = {
            path = "/vault/data"
          }
        }
        dataStorage = {
          enabled = true
          size    = "10Gi"
        }
        service = {
          type = "LoadBalancer"
        }
      }
    })
  ]
}

