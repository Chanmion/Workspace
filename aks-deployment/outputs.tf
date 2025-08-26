output "cluster_endpoint" {
  value = azurerm_kubernetes_cluster.aks.kube_config[0].host
}

output "cluster_ca_cert" {
  value = azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate
}

output "token" {
  value = azurerm_kubernetes_cluster.aks.kube_config[0].access_token
}
