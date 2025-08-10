variable "tfc_organization" {}
variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-aks"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "aks_cluster_name" {
  description = "AKS cluster name"
  type        = string
  default     = "my-aks-cluster"
}

variable "dns_prefix" {
  description = "DNS prefix for AKS"
  type        = string
  default     = "myaks"
}

variable "node_count" {
  description = "Number of AKS nodes"
  type        = number
  default     = 2
}

variable "node_vm_size" {
  description = "VM size for nodes"
  type        = string
  default     = "standard_a2_v2"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "dev"
}

