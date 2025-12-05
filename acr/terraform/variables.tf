# Variables for ACR Standalone Deployment

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group (new or existing)"
  type        = string
  default     = "rg-shared-container-registry"
}

variable "use_existing_resource_group" {
  description = "Use existing resource group instead of creating new one"
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "shared"
}

variable "acr_name" {
  description = "Name of Azure Container Registry (must be globally unique, alphanumeric only)"
  type        = string
  
  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "ACR name must be 5-50 characters, alphanumeric only (no hyphens or underscores)."
  }
}

variable "acr_sku" {
  description = "SKU for Azure Container Registry (Basic, Standard, Premium)"
  type        = string
  default     = "Basic"
  
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.acr_sku)
    error_message = "ACR SKU must be Basic, Standard, or Premium."
  }
}
