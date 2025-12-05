# Resource Group
# In Azure, all infrastructure elements such as virtual machines, storage, 
# and our Kubernetes cluster need to be attached to a resource group.
resource "azurerm_resource_group" "aks-rg" {
  name     = var.resource_group_name
  location = var.location
}

# Azure Container Registry
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.aks-rg.name
  location            = var.location
  sku                 = "Standard"
  admin_enabled       = false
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

# Role Assignment for ACR Pull
resource "azurerm_role_assignment" "role_acrpull" {
  scope                            = azurerm_container_registry.acr.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity.0.object_id
  skip_service_principal_aad_check = true
}

# Deploy game arcade automatically after cluster is ready
resource "null_resource" "deploy_apps" {
  depends_on = [azurerm_kubernetes_cluster.aks, local_file.kubeconfig]

  provisioner "local-exec" {
    command = <<EOT
      echo "🎮 Deploying Game Arcade to AKS cluster..."
      sleep 30
      export KUBECONFIG=${path.root}/kubeconfig

      echo "🎮 Deploying 2048 Game..."
      kubectl apply -f ${path.root}/../apps/game-2048.yaml

      echo "🎮 Deploying Tetris..."
      kubectl apply -f ${path.root}/../apps/tetris.yaml

      echo "🎮 Deploying Super Mario..."
      kubectl apply -f ${path.root}/../apps/super-mario.yaml

      echo "🎮 Deploying Pacman..."
      kubectl apply -f ${path.root}/../apps/pacman.yaml

      echo "🎮 Deploying Snake..."
      kubectl apply -f ${path.root}/../apps/snake.yaml

      echo "🎮 Deploying Space Invaders..."
      kubectl apply -f ${path.root}/../apps/space-invaders.yaml

      echo "🎮 Deploying Minesweeper..."
      kubectl apply -f ${path.root}/../apps/minesweeper.yaml

      echo "🎮 Deploying Flappy Bird..."
      kubectl apply -f ${path.root}/../apps/flappy-bird.yaml

      echo "🎮 Deploying Chrome Dino..."
      kubectl apply -f ${path.root}/../apps/chrome-dino.yaml

      echo "🎮 Deploying Doom..."
      kubectl apply -f ${path.root}/../apps/doom.yaml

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
