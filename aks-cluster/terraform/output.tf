# Outputs for AKS Cluster

output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.name
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.id
}

output "aks_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.fqdn
}

output "kubeconfig_path" {
  description = "Path to kubeconfig file"
  value       = "${path.module}/kubeconfig"
}

output "shared_acr_login_server" {
  description = "Login server of the shared ACR"
  value       = data.azurerm_container_registry.shared.login_server
}

output "resource_group_name" {
  description = "Name of the AKS resource group"
  value       = azurerm_resource_group.aks-rg.name
}

output "kubectl_commands" {
  description = "Useful kubectl commands"
  value = <<-EOT
    # Set kubeconfig
    export KUBECONFIG=${path.module}/kubeconfig
    
    # Get all pods
    kubectl get pods --all-namespaces
    
    # Get services
    kubectl get services --all-namespaces
    
    # Get game URLs
    kubectl get ingress --all-namespaces
  EOT
}

output "deployment_summary" {
  description = "Deployment summary"
  value = <<-EOT
    
    ╔═══════════════════════════════════════════════════════════╗
    ║         AKS Cluster Deployed Successfully! ☸️             ║
    ╚═══════════════════════════════════════════════════════════╝
    
    📦 Resource Group:    ${azurerm_resource_group.aks-rg.name}
    📍 Location:          ${var.location}
    
    ☸️  AKS Cluster:
       Name:              ${azurerm_kubernetes_cluster.aks.name}
       Kubernetes:        ${var.kubernetes_version}
       Nodes:             ${var.system_node_count}
       FQDN:              ${azurerm_kubernetes_cluster.aks.fqdn}
    
    🐳 Shared ACR:
       Name:              ${data.azurerm_container_registry.shared.name}
       Login Server:      ${data.azurerm_container_registry.shared.login_server}
    
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    
    🎯 Access Your Cluster:
    
    export KUBECONFIG=${path.module}/kubeconfig
    kubectl get pods --all-namespaces
    kubectl get services --all-namespaces
    
  EOT
}
