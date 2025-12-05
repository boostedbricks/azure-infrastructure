# Variables for Container Apps Environment

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group for Container Apps"
  type        = string
  default     = "cae-arcade-rg"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "environment_name" {
  description = "Name of the Container App Environment"
  type        = string
  default     = "cae-arcade-env"
}

variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  type        = string
  default     = "cae-arcade-logs"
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
