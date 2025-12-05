# Variables for AKS Cluster

variable "resource_group_name" {
  description = "Name of the resource group for AKS"
  type        = string
  default     = "aks-arcade-rg"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-arcade-cluster"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.28"
}

variable "system_node_count" {
  description = "Number of nodes in the default node pool"
  type        = number
  default     = 2
}

# NEW: Shared ACR variables
variable "shared_acr_name" {
  description = "Name of the shared Azure Container Registry"
  type        = string
  default     = "acrhextechchest"
}

variable "shared_acr_resource_group" {
  description = "Resource group containing the shared ACR"
  type        = string
  default     = "rg-shared-container-registry"
}
