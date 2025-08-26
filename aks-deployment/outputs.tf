output "cluster_endpoint" {
  value = azurerm_kubernetes_cluster.aks.kube_config[0].host
}

output "cluster_ca_cert" {
  value = azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate
}

output "client_certificate" {
  value = azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate
}

output "client_key" {
  value = azurerm_kubernetes_cluster.aks.kube_config[0].client_key
}
