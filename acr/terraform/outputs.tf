# Outputs for ACR Standalone Deployment
# Use these values in your Container App deployments

output "resource_group_name" {
  description = "Name of the resource group"
  value       = local.resource_group_name
}

output "location" {
  description = "Azure region"
  value       = local.location
}

output "acr_name" {
  description = "Name of the Azure Container Registry"
  value       = azurerm_container_registry.main.name
}

output "acr_id" {
  description = "ID of the Azure Container Registry"
  value       = azurerm_container_registry.main.id
}

output "acr_login_server" {
  description = "Login server URL for ACR"
  value       = azurerm_container_registry.main.login_server
}

# Commands to export for use in shell scripts
output "export_commands" {
  description = "Commands to export values as environment variables"
  value = <<-EOT
    # Copy and run these in your terminal:
    export ACR_NAME="${azurerm_container_registry.main.name}"
    export ACR_LOGIN_SERVER="${azurerm_container_registry.main.login_server}"
    export RESOURCE_GROUP="${local.resource_group_name}"
    export LOCATION="${local.location}"
  EOT
}

# Summary output for quick reference
output "deployment_summary" {
  description = "Summary of deployed infrastructure"
  value = <<-EOT
    
    ╔═══════════════════════════════════════════════════════════╗
    ║         ACR Deployed Successfully! 🐳                     ║
    ╚═══════════════════════════════════════════════════════════╝
    
    📦 Resource Group:    ${local.resource_group_name}
    📍 Location:          ${local.location}
    
    🐳 Container Registry:
       Name:              ${azurerm_container_registry.main.name}
       Login Server:      ${azurerm_container_registry.main.login_server}
       SKU:               ${azurerm_container_registry.main.sku}
       Purpose:           Shared across all Container App Environments
    
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    
    🎯 Next Steps:
    
    1. Login to ACR:
       az acr login --name ${azurerm_container_registry.main.name}
    
    2. Push Snake game:
       docker tag snake-game:latest ${azurerm_container_registry.main.login_server}/snake-game:latest
       docker push ${azurerm_container_registry.main.login_server}/snake-game:latest
    
    3. Reference ACR in your Container App Terraform:
       
       data "azurerm_container_registry" "shared" {
         name                = "${azurerm_container_registry.main.name}"
         resource_group_name = "${local.resource_group_name}"
       }
       
       registry {
         server   = data.azurerm_container_registry.shared.login_server
         identity = "system"  # Use managed identity
       }
    
    4. Grant Container App AcrPull permission:
       
       resource "azurerm_role_assignment" "acr_pull" {
         scope                = data.azurerm_container_registry.shared.id
         role_definition_name = "AcrPull"
         principal_id         = azurerm_container_app.app.identity[0].principal_id
       }
    
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    
    💰 Estimated Monthly Cost: ~$${azurerm_container_registry.main.sku == "Basic" ? "5" : azurerm_container_registry.main.sku == "Standard" ? "20" : "50"}
    
    🗑️  To destroy:
       terraform destroy --auto-approve
    
  EOT
}

