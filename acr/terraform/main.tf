# Azure Container Registry - Standalone Deployment
# This creates ONLY the ACR - use across multiple Container App Environments
# Deploy this ONCE, reference from all your projects

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# Resource Group for ACR (or use existing)
resource "azurerm_resource_group" "acr" {
  count    = var.use_existing_resource_group ? 0 : 1
  name     = var.resource_group_name
  location = var.location

  tags = {
    Environment = var.environment
    Purpose     = "container-registry"
    ManagedBy   = "terraform"
  }
}

# Data source for existing resource group (if using existing)
data "azurerm_resource_group" "existing" {
  count = var.use_existing_resource_group ? 1 : 0
  name  = var.resource_group_name
}

# Local to handle both new and existing RG
locals {
  resource_group_name = var.use_existing_resource_group ? data.azurerm_resource_group.existing[0].name : azurerm_resource_group.acr[0].name
  location            = var.use_existing_resource_group ? data.azurerm_resource_group.existing[0].location : azurerm_resource_group.acr[0].location
}

# Azure Container Registry
resource "azurerm_container_registry" "main" {
  name                = var.acr_name
  resource_group_name = local.resource_group_name
  location            = local.location
  sku                 = var.acr_sku
  admin_enabled       = false  # Use managed identities instead

  # Enable geo-replication for higher SKUs (optional)
  # Uncomment and configure for Premium SKU only
  # dynamic "georeplications" {
  #   for_each = var.acr_sku == "Premium" ? var.geo_replications : []
  #   content {
  #     location = georeplications.value.location
  #     tags     = georeplications.value.tags
  #   }
  # }

  tags = {
    Environment = var.environment
    Purpose     = "container-registry"
    ManagedBy   = "terraform"
    SharedResource = "true"  # Used across multiple environments
  }
}
