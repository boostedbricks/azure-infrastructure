output "aks_id" {
  value = azurerm_kubernetes_cluster.aks.id
}

output "aks_fqdn" {
  value = azurerm_kubernetes_cluster.aks.fqdn
}

output "aks_node_rg" {
  value = azurerm_kubernetes_cluster.aks.node_resource_group
}

output "acr_id" {
  value = azurerm_container_registry.acr.id
}

output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}

resource "local_file" "kubeconfig" {
  depends_on = [azurerm_kubernetes_cluster.aks]
  filename   = "kubeconfig"
  content    = azurerm_kubernetes_cluster.aks.kube_config_raw
}

output "app_status" {
  value = <<EOT

📊 QUICK STATUS CHECK:
  kubectl get svc --field-selector spec.type=LoadBalancer

🔍 CHECK DEPLOYMENT STATUS:
  export KUBECONFIG=${path.root}/kubeconfig
  kubectl get pods --all-namespaces
  kubectl get services

🔧 TROUBLESHOOTING:
  # If pods aren't running
  kubectl describe pod <pod-name>
  
  # If services stuck in pending
  kubectl describe service <service-name>

  # Check cluster events
  kubectl get events --sort-by='.lastTimestamp'

  # Force restart a deployment
  kubectl rollout restart deployment game-2048
  kubectl rollout restart deployment tetris
  kubectl rollout restart deployment super-mario

🌐 GET GAME URLs (wait 2-3 mins for LoadBalancer IPs):
  kubectl get service game-2048-service    # 2048 Game
  kubectl get service tetris-service       # Tetris
  kubectl get service mario-service        # Super Mario

💡 USEFUL COMMANDS:
  # Watch services until IPs are assigned
  kubectl get svc --watch

  # Scale a game for more players
  kubectl scale deployment game-2048 --replicas=5
  kubectl scale deployment tetris --replicas=5
  kubectl scale deployment super-mario --replicas=5

  # View game logs
  kubectl logs -l app=game-2048 --tail=50
  kubectl logs -l app=tetris --tail=50
  kubectl logs -l app=super-mario --tail=50

  # Check all pods
  kubectl get pods -o wide

📊 CLUSTER INFO:
  Name:     ${azurerm_kubernetes_cluster.aks.name}
  Nodes:    ${azurerm_kubernetes_cluster.aks.default_node_pool[0].node_count}
  Location: ${azurerm_kubernetes_cluster.aks.location}
  Version:  ${azurerm_kubernetes_cluster.aks.kubernetes_version}

╔════════════════════════════════════════════════════════════╗
║         🎮 GAME ARCADE DEPLOYED SUCCESSFULLY 🎮            ║
╚════════════════════════════════════════════════════════════╝

🎮 GAMES DEPLOYED (3 total):
  ✓ 2048 Game        - Addictive puzzle game (2 replicas)
  ✓ Tetris           - Classic block stacker (2 replicas)
  ✓ Super Mario      - Nintendo classic (2 replicas)

🎯 ACCESS YOUR GAMES:
  Once EXTERNAL-IPs appear, open them in your browser:
  - http://<game-2048-service-IP>    → 2048 Game
  - http://<tetris-service-IP>       → Tetris
  - http://<mario-service-IP>        → Super Mario

╚════════════════════════════════════════════════════════════╝

EOT
  description = "Post-deployment instructions and game arcade status"
}
