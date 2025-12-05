# 🐳 ACR Access Guide - AKS & Container Apps

This guide explains how both your AKS cluster and Container Apps can pull images from the same ACR.

## 🏗️ Architecture

```
┌─────────────────────────────────────┐
│  rg-shared-container-registry       │
│  ┌───────────────────────────────┐  │
│  │  Azure Container Registry     │  │
│  │  (yourarcadecr)               │  │
│  │                               │  │
│  │  Images:                      │  │
│  │  - snake-game:latest          │  │
│  │  - pacman-game:latest         │  │
│  │  - tetris-game:latest         │  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
           ↓ ↓ ↓ (both pull from ACR)
     ┌─────┘   └─────┐
     ↓               ↓
┌─────────┐    ┌──────────────────┐
│   AKS   │    │  Container Apps  │
│ Cluster │    │   Environment    │
└─────────┘    └──────────────────┘
```

## ✅ How It Works

Both AKS and Container Apps use **Azure Managed Identity** with **AcrPull role** to access the registry.

**Key concept:** ACR uses Azure RBAC (Role-Based Access Control). Any Azure service with the right permissions can pull images.

## 🎯 AKS Cluster Access

### Option 1: Already Configured (If you set it up before)

Your existing AKS cluster likely already has this in Terraform:

```hcl
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}
```

### Option 2: Grant Access to Existing AKS Cluster

If your AKS cluster already exists, grant access manually or via Terraform:

**Via Azure CLI:**
```bash
# Get AKS kubelet identity
AKS_IDENTITY=$(az aks show \
  --resource-group aks_tf_rg \
  --name my-aks-cluster \
  --query identityProfile.kubeletidentity.objectId \
  --output tsv)

# Get ACR ID
ACR_ID=$(az acr show \
  --name yourarcadecr \
  --query id \
  --output tsv)

# Grant AcrPull permission
az role assignment create \
  --assignee $AKS_IDENTITY \
  --role AcrPull \
  --scope $ACR_ID
```

**Via Terraform (Add to your AKS Terraform):**
```hcl
data "azurerm_container_registry" "shared" {
  name                = "yourarcadecr"
  resource_group_name = "rg-shared-container-registry"
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = data.azurerm_container_registry.shared.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}
```

### Using Images in AKS

In your Kubernetes manifests:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: snake-game
spec:
  template:
    spec:
      containers:
      - name: snake
        image: yourarcadecr.azurecr.io/snake-game:latest
        # No imagePullSecrets needed! Uses managed identity
```

## 🎯 Container Apps Access

Each Container App gets its own System-Assigned Managed Identity and needs AcrPull permission.

### In Container App Terraform

```hcl
# Reference the shared ACR
data "azurerm_container_registry" "shared" {
  name                = "yourarcadecr"
  resource_group_name = "rg-shared-container-registry"
}

# Container App with managed identity
resource "azurerm_container_app" "snake" {
  name                         = "snake-game"
  container_app_environment_id = var.cae_id
  resource_group_name          = var.resource_group_name
  revision_mode               = "Single"

  # Enable system-assigned managed identity
  identity {
    type = "SystemAssigned"
  }

  # Configure registry access
  registry {
    server   = data.azurerm_container_registry.shared.login_server
    identity = "system"  # Use the system-assigned identity
  }

  template {
    container {
      name   = "snake"
      image  = "${data.azurerm_container_registry.shared.login_server}/snake-game:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}

# Grant AcrPull permission to the Container App's identity
resource "azurerm_role_assignment" "snake_acr_pull" {
  scope                = data.azurerm_container_registry.shared.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_container_app.snake.identity[0].principal_id
}
```

**Key points:**
- ✅ Each Container App needs its own role assignment
- ✅ Uses system-assigned managed identity (no passwords!)
- ✅ Registry block tells Container Apps where to pull from

## 📤 Pushing Images to Shared ACR

From any machine with Azure CLI:

```bash
# Login to ACR
az acr login --name yourarcadecr

# Tag image
docker tag snake-game:latest yourarcadecr.azurecr.io/snake-game:latest

# Push
docker push yourarcadecr.azurecr.io/snake-game:latest

# Both AKS and Container Apps can now pull this image!
```

## 🔐 Security Model

### What's Secure:
✅ **No passwords/secrets** - Uses Azure Managed Identity
✅ **Principle of least privilege** - Only AcrPull, not push
✅ **Audit trail** - All access logged in Azure Activity Log
✅ **Private registry** - Not publicly accessible

### Access Control:
- **ACR** = Stores images
- **AKS kubelet identity** = Can pull images
- **Container App identities** = Each app can pull images
- **Your local machine** = Can push images (via `az acr login`)

## 🎯 Complete Example Workflow

### Step 1: Deploy ACR (One Time)
```bash
cd ~/Projects/azure-infrastructure/acr-foundation
terraform apply
```

### Step 2: Grant AKS Access (One Time)
```bash
# If not already in your AKS Terraform
az role assignment create \
  --assignee $(az aks show --resource-group aks_tf_rg --name my-aks-cluster --query identityProfile.kubeletidentity.objectId -o tsv) \
  --role AcrPull \
  --scope $(az acr show --name yourarcadecr --query id -o tsv)
```

### Step 3: Push Images
```bash
cd ~/Projects/browser-games/snake
docker build -t snake-game:latest .
az acr login --name yourarcadecr
docker tag snake-game:latest yourarcadecr.azurecr.io/snake-game:latest
docker push yourarcadecr.azurecr.io/snake-game:latest
```

### Step 4: Deploy to AKS
```bash
# In your Kubernetes manifest
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: snake
spec:
  replicas: 2
  selector:
    matchLabels:
      app: snake
  template:
    metadata:
      labels:
        app: snake
    spec:
      containers:
      - name: snake
        image: yourarcadecr.azurecr.io/snake-game:latest
EOF
```

### Step 5: Deploy to Container Apps
```bash
# Via Terraform (creates app + grants ACR access automatically)
cd ~/Projects/browser-games/snake/terraform
terraform apply
```

## 🐛 Troubleshooting

### AKS Can't Pull Images

**Error:** `Failed to pull image: unauthorized`

**Fix:**
```bash
# Verify role assignment exists
az role assignment list \
  --assignee $(az aks show --resource-group aks_tf_rg --name my-aks-cluster --query identityProfile.kubeletidentity.objectId -o tsv) \
  --scope $(az acr show --name yourarcadecr --query id -o tsv)

# If not present, create it
az role assignment create \
  --assignee $(az aks show --resource-group aks_tf_rg --name my-aks-cluster --query identityProfile.kubeletidentity.objectId -o tsv) \
  --role AcrPull \
  --scope $(az acr show --name yourarcadecr --query id -o tsv)

# Wait a few minutes for propagation
```

### Container App Can't Pull Images

**Error:** `Failed to pull image from registry`

**Fix:**
Check your Terraform has both:
1. `identity { type = "SystemAssigned" }` on the Container App
2. `azurerm_role_assignment` resource granting AcrPull

### Can't Push to ACR

**Error:** `unauthorized: authentication required`

**Fix:**
```bash
az acr login --name yourarcadecr
```

## 💰 Cost Implications

**ACR Cost:** ~$5/month (Basic) regardless of how many clusters/apps use it

**No additional cost for:**
- AKS pulling images
- Container Apps pulling images
- Number of role assignments

**You only pay for:**
- ACR storage
- Image transfers out of Azure (minimal for same-region)

## 📚 Summary

| Service | Access Method | Configuration |
|---------|---------------|---------------|
| **AKS** | Kubelet managed identity + AcrPull role | One-time role assignment |
| **Container Apps** | System-assigned identity + AcrPull role | Per-app role assignment in Terraform |
| **Your Machine** | Azure CLI authentication | `az acr login` |

**Both can pull from the same ACR!** ✅

---

**Ready to deploy?** Run `terraform apply` in the acr-foundation directory! 🚀
