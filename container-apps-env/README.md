# Container Apps Arcade - Serverless Game Deployment

Automated Azure Container Apps deployment with 10 classic and modern games - fully serverless!

## 🎮 What Gets Deployed

### Infrastructure
- **Container Apps Environment**: Serverless Kubernetes-style environment
- **Log Analytics Workspace**: For monitoring and logging
- **Resource Group**: All resources in eastus region

### Games (All Auto-deployed via Terraform)
1. **2048** - Addictive tile puzzle game
2. **Tetris** - Classic falling blocks
3. **Super Mario** - Platform jumping action
4. **Pacman** - Classic arcade maze game
5. **Snake** - Retro snake game
6. **Space Invaders** - Retro space shooter
7. **Minesweeper** - Logic puzzle game
8. **Flappy Bird** - Modern mobile classic
9. **Chrome Dino** - The famous offline Chrome game
10. **Doom** - Classic FPS shooter

## 🚀 Quick Start

### Prerequisites
```bash
# Install required tools
az login
terraform --version  # Need v1.0+
```

### Deploy Everything
```bash
cd ~/Projects/cae-arcade/terraform
terraform init
terraform apply --auto-approve
```

**Deployment time**: ~3-5 minutes

### Get Your Game URLs
After deployment, Terraform will output all game URLs automatically:
```bash
terraform output all_game_urls
```

Or get individual URLs:
```bash
terraform output game_2048_url
terraform output pacman_url
# etc...
```

Open any URL in your browser and start playing!

## 📂 Project Structure
```
~/Projects/cae-arcade/
├── terraform/
│   ├── main.tf              # Infrastructure + all 10 games
│   ├── variables.tf         # Variable definitions
│   ├── terraform.tfvars     # Your config values
│   ├── outputs.tf           # Game URLs and info
│   └── providers.tf         # Azure provider config
└── README.md
```

## 🎯 Why Container Apps?

### Advantages over AKS:
- **Serverless**: No cluster management, no node pools
- **Cost-effective**: Pay only for what you use (can scale to zero)
- **Built-in HTTPS**: Every app gets a secure HTTPS endpoint
- **Auto-scaling**: Scales 1-3 replicas based on traffic
- **Faster deployment**: 3-5 minutes vs 5-7 minutes for AKS
- **Simpler**: No kubectl needed, managed entirely by Terraform

### Container Apps Features:
- Each game runs independently
- Built-in load balancing
- Automatic TLS/SSL certificates
- Scale to zero when not in use (save costs!)
- Integrated logging with Log Analytics

## 💡 Cool Commands to Try

### Scaling
```bash
# Scale a specific game
az containerapp update \
  --name pacman \
  --resource-group cae-arcade-rg \
  --min-replicas 0 \
  --max-replicas 10
```

### Monitoring
```bash
# List all container apps
az containerapp list \
  --resource-group cae-arcade-rg \
  --output table

# View logs for a specific game
az containerapp logs show \
  --name game-2048 \
  --resource-group cae-arcade-rg \
  --follow
```

### Get App Status
```bash
# Check revision status
az containerapp revision list \
  --name super-mario \
  --resource-group cae-arcade-rg \
  --output table
```

## 🔧 Customization

### Change Scaling Limits
Edit `main.tf` and modify the template block:
```hcl
template {
  container {
    name   = "game-2048"
    image  = "alexwhen/docker-2048:latest"
    cpu    = 0.5      # Increase CPU
    memory = "1.0Gi"  # Increase memory
  }

  min_replicas = 0    # Scale to zero
  max_replicas = 10   # Scale up to 10
}
```

Then apply:
```bash
terraform apply
```

### Add More Games
1. Add a new `azurerm_container_app` resource in `main.tf`
2. Add the output URL in `outputs.tf`
3. Run `terraform apply`

Example:
```hcl
resource "azurerm_container_app" "new_game" {
  name                         = "new-game"
  container_app_environment_id = azurerm_container_app_environment.arcade_env.id
  resource_group_name          = azurerm_resource_group.cae_rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "new-game"
      image  = "username/new-game:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }

    min_replicas = 1
    max_replicas = 3
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}
```

## 🗑️ Cleanup

**Delete everything** (stops all Azure charges):
```bash
cd ~/Projects/cae-arcade/terraform
terraform destroy --auto-approve
```

**Cost info**: Container Apps charges based on usage. If games aren't being played, costs are minimal (Log Analytics ~$2-5/month if scaled to zero).

## 📊 Terraform Outputs

After deployment, Terraform shows:
- Resource group name
- Container Apps Environment name
- All 10 game URLs ready to click and play

## 🐛 Troubleshooting

### Container app not starting
```bash
az containerapp show \
  --name game-2048 \
  --resource-group cae-arcade-rg
```

### Check logs for errors
```bash
az containerapp logs show \
  --name pacman \
  --resource-group cae-arcade-rg \
  --tail 50
```

### Revision issues
```bash
az containerapp revision list \
  --name tetris \
  --resource-group cae-arcade-rg \
  --output table
```

## 📊 Cost Comparison

### Container Apps vs AKS:
| Feature | Container Apps | AKS |
|---------|---------------|-----|
| **Base cost** | ~$0 (when idle) | ~$145/month |
| **Management** | Fully managed | You manage nodes |
| **Scaling** | Auto (including to zero) | Manual/HPA |
| **Setup time** | 3-5 minutes | 5-7 minutes |
| **Complexity** | Low | Medium-High |

## 🎯 Next Steps

- Monitor usage in Azure Portal
- Set up custom domains
- Add authentication with Easy Auth
- Implement traffic splitting for A/B testing
- Add more games to the arcade
- Configure auto-scaling rules based on HTTP requests

## 📚 Resources

- [Azure Container Apps Documentation](https://docs.microsoft.com/en-us/azure/container-apps/)
- [Terraform AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Container Apps Pricing](https://azure.microsoft.com/en-us/pricing/details/container-apps/)

---

**Made with ❤️ for serverless gaming and learning Azure Container Apps**
