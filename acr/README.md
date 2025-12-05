# 🐳 ACR Foundation - Terraform Configuration

Foundational infrastructure for the browser games arcade project. Deploy this ONCE to create:
- Resource Group
- Azure Container Registry (ACR)
- Container App Environment
- Optional: Log Analytics for monitoring

## 📋 Prerequisites

✅ Azure CLI installed and logged in  
✅ Terraform >= 1.0 installed  
✅ Azure subscription with Contributor access  
✅ Unique name for your ACR (alphanumeric only, 5-50 chars)

## 🚀 Quick Start

### Step 1: Get Your Azure Subscription ID

```bash
az login
az account show --query id --output tsv
```

Copy the subscription ID.

### Step 2: Configure Variables

```bash
cd ~/Projects/azure-infrastructure/acr-foundation

# Copy example to actual config
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars
```

**Update these values:**
```hcl
subscription_id = "YOUR-SUBSCRIPTION-ID-HERE"
acr_name        = "robertarcade"  # Change to YOUR unique name
```

### Step 3: Initialize Terraform

```bash
terraform init
```

### Step 4: Plan Deployment

```bash
terraform plan
```

Review the resources to be created:
- ✓ Resource Group
- ✓ Azure Container Registry
- ✓ Container App Environment

### Step 5: Deploy!

```bash
terraform apply

# Or skip confirmation:
terraform apply --auto-approve
```

**Deployment time:** ~2-3 minutes

### Step 6: Save Outputs

```bash
# View all outputs
terraform output

# Export to environment variables
eval $(terraform output -raw export_commands)

# Verify
echo $ACR_NAME
echo $ACR_LOGIN_SERVER
```

## 📂 Project Structure

```
acr-foundation/
├── main.tf                    # Main infrastructure config
├── variables.tf               # Variable definitions
├── outputs.tf                 # Output values
├── providers.tf               # Provider configuration
├── terraform.tfvars.example   # Example configuration
├── terraform.tfvars           # Your actual config (gitignored)
└── README.md                  # This file
```

## 🔧 Configuration Options

### ACR SKU Options

```hcl
acr_sku = "Basic"     # $5/mo  - 10GB storage  - Good for dev
acr_sku = "Standard"  # $20/mo - 100GB storage - Webhooks enabled
acr_sku = "Premium"   # $50/mo - 500GB storage - Geo-replication
```

**Recommendation:** Start with `Basic`, upgrade later if needed.

### Monitoring

```hcl
enable_monitoring = false  # No extra cost
enable_monitoring = true   # +$2-5/mo for Log Analytics
```

**Recommendation:** Start `false`, enable when you need detailed logs.

### Naming Convention

All resources are tagged with:
- `Environment`: dev/staging/prod
- `Project`: arcade
- `ManagedBy`: terraform

## 📤 Using the ACR

### Login to ACR

```bash
az acr login --name $(terraform output -raw acr_name)
```

### Push Images

```bash
# Tag your local image
docker tag snake-game:latest $(terraform output -raw acr_login_server)/snake-game:latest

# Push to ACR
docker push $(terraform output -raw acr_login_server)/snake-game:latest

# Verify
az acr repository list --name $(terraform output -raw acr_name)
```

### List Images

```bash
# All repositories
az acr repository list --name $(terraform output -raw acr_name)

# Tags for specific image
az acr repository show-tags \
  --name $(terraform output -raw acr_name) \
  --repository snake-game
```

## 🎯 Next Steps After Deployment

1. **Push Snake game to ACR:**
   ```bash
   cd ~/Projects/browser-games/snake
   az acr login --name $ACR_NAME
   docker tag snake-game:latest $ACR_LOGIN_SERVER/snake-game:latest
   docker push $ACR_LOGIN_SERVER/snake-game:latest
   ```

2. **Create Snake Container App Terraform:**
   - Reference ACR using data source
   - Use managed identity for ACR pull
   - Deploy using Terraform

3. **Set up CI/CD:**
   - GitHub Actions to build + push to ACR
   - Auto-deploy to Container Apps

## 🔄 Updating Infrastructure

### Update Configuration

```bash
# Edit terraform.tfvars
nano terraform.tfvars

# Plan changes
terraform plan

# Apply changes
terraform apply
```

### Upgrade ACR SKU

```hcl
# In terraform.tfvars
acr_sku = "Standard"  # Upgrade from Basic
```

```bash
terraform apply
```

**Note:** SKU can only be upgraded, not downgraded.

## 🗑️ Cleanup

### Destroy All Infrastructure

```bash
# Preview what will be destroyed
terraform plan -destroy

# Destroy everything
terraform destroy

# Or skip confirmation
terraform destroy --auto-approve
```

**⚠️ WARNING:** This will delete:
- All container images in ACR
- Container App Environment
- Resource Group and all resources

**Make sure to:**
1. Backup any important images
2. Destroy all Container Apps first
3. Confirm you want to delete everything

## 🐛 Troubleshooting

### ACR Name Already Exists

**Error:** `ACR name 'yourarcadecr' is already taken`

**Solution:** ACR names are globally unique. Try:
- `robertarcade`
- `robertgames2024`
- `rkarcade`
- Add random numbers: `robertarcade42`

### Permission Denied

**Error:** `insufficient permissions`

**Solution:** Verify Azure permissions:
```bash
az account show
az role assignment list --assignee $(az account show --query user.name -o tsv)
```

You need `Contributor` or `Owner` role.

### Terraform State Lock

**Error:** `Error acquiring the state lock`

**Solution:** Someone else is running terraform, or previous run failed:
```bash
# List locks
terraform force-unlock LOCK_ID

# Or remove state lock file (local state only)
rm -rf .terraform/
terraform init
```

### Can't Push to ACR

**Error:** `unauthorized: authentication required`

**Solution:** Login to ACR:
```bash
az acr login --name $(terraform output -raw acr_name)
```

## 💰 Cost Breakdown

**Monthly Costs (Basic SKU):**
- Resource Group: Free
- ACR Basic: ~$5/month
- Container App Environment: Free (only pay for apps)
- Monitoring (if enabled): ~$2-5/month

**Total: ~$5-10/month**

**Container Apps cost separately based on:**
- CPU/Memory allocated
- Execution time
- Number of requests

## 📊 Outputs Reference

After deployment, these outputs are available:

| Output | Description | Usage |
|--------|-------------|-------|
| `acr_name` | ACR name | `az acr login --name` |
| `acr_login_server` | ACR URL | Docker image tags |
| `resource_group_name` | RG name | Resource deployments |
| `container_app_environment_id` | CAE ID | Container App deployments |
| `export_commands` | Shell exports | Source in scripts |
| `deployment_summary` | Full summary | Quick reference |

## 🔐 Security Best Practices

✅ **Admin access disabled** - Uses managed identities  
✅ **Private registry** - Not publicly accessible  
✅ **RBAC enabled** - Granular permissions  
✅ **Terraform state** - Add to `.gitignore`  

**Don't commit:**
- `terraform.tfvars` (has subscription ID)
- `*.tfstate` files
- `.terraform/` directory

## 📚 Additional Resources

- [Azure Container Registry Docs](https://docs.microsoft.com/azure/container-registry/)
- [Container Apps Docs](https://docs.microsoft.com/azure/container-apps/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

---

**Ready to deploy? Run `terraform apply` and let's go! 🚀**

Questions? Issues? Check the troubleshooting section above.
