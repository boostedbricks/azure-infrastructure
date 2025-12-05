# AKS Cluster - Updated to use Shared ACR
# This config removes the embedded ACR and references the shared one

# Resource Group for AKS
resource "azurerm_resource_group" "aks-rg" {
  name     = var.resource_group_name
  location = var.location
}

# Reference the shared ACR (deployed separately)
data "azurerm_container_registry" "shared" {
  name                = var.shared_acr_name
  resource_group_name = var.shared_acr_resource_group
}

# AKS Cluster
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.cluster_name
  kubernetes_version  = var.kubernetes_version
  location            = var.location
  resource_group_name = azurerm_resource_group.aks-rg.name
  dns_prefix          = var.cluster_name

  default_node_pool {
    name                 = "system"
    node_count           = var.system_node_count
    vm_size              = "Standard_DS2_v2"
    type                 = "VirtualMachineScaleSets"
    zones                = [1, 2, 3]
    auto_scaling_enabled = false
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    load_balancer_sku = "standard"
    network_plugin    = "kubenet"
  }
}

# Role Assignment for ACR Pull - Now references shared ACR
resource "azurerm_role_assignment" "role_acrpull" {
  scope                            = data.azurerm_container_registry.shared.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity.0.object_id
  skip_service_principal_aad_check = true
}

# Generate kubeconfig file
resource "local_file" "kubeconfig" {
  depends_on = [azurerm_kubernetes_cluster.aks]
  filename   = "${path.module}/kubeconfig"
  content    = azurerm_kubernetes_cluster.aks.kube_config_raw
}

# Deploy game arcade automatically after cluster is ready
resource "null_resource" "deploy_apps" {
  depends_on = [azurerm_kubernetes_cluster.aks, local_file.kubeconfig]

  provisioner "local-exec" {
    command = <<EOT
      echo "🎮 Deploying Game Arcade to AKS cluster..."
      sleep 30
      export KUBECONFIG=${path.module}/kubeconfig

      echo "🎮 Deploying 2048 Game..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/game-2048.yaml

      echo "🎮 Deploying Tetris..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/tetris.yaml

      echo "🎮 Deploying Super Mario..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/super-mario.yaml

      echo "🎮 Deploying Pacman..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/pacman.yaml

      echo "🎮 Deploying Snake..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/snake.yaml

      echo "🎮 Deploying Space Invaders..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/space-invaders.yaml

      echo "🎮 Deploying Minesweeper..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/minesweeper.yaml

      echo "🎮 Deploying Flappy Bird..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/flappy-bird.yaml

      echo "🎮 Deploying Chrome Dino..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/chrome-dino.yaml

      echo "🎮 Deploying Doom..."
      kubectl apply -f ${path.module}/../../applications/kubernetes-manifests/doom.yaml

      echo "⏳ Waiting for game pods to start..."
      sleep 20

      echo ""
      echo "✅ Game Arcade deployed! 10 games ready to play!"
      echo ""
      kubectl get pods --all-namespaces
    EOT
  }

  triggers = {
    always_run = timestamp()
  }
}
