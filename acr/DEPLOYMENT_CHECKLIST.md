# ACR Foundation Deployment Checklist

Use this checklist to ensure smooth deployment.

## ☑️ Pre-Deployment

- [ ] Azure CLI installed (`az --version`)
- [ ] Terraform installed (`terraform --version`)
- [ ] Logged into Azure (`az login`)
- [ ] Contributor/Owner access to subscription
- [ ] Unique ACR name chosen (5-50 alphanumeric chars)

## ☑️ Configuration

- [ ] Copied `terraform.tfvars.example` to `terraform.tfvars`
- [ ] Set `subscription_id` (get with: `az account show --query id -o tsv`)
- [ ] Set unique `acr_name` (e.g., `robertarcade`, `rkgames2024`)
- [ ] Verified `location` (default: `eastus`)
- [ ] Chosen `acr_sku` (default: `Basic`)
- [ ] Decided on `enable_monitoring` (default: `false`)

## ☑️ Deployment

- [ ] Run `terraform init` (initializes providers)
- [ ] Run `terraform plan` (preview changes)
- [ ] Review plan output carefully
- [ ] Run `terraform apply` (deploy infrastructure)
- [ ] Confirm with `yes` when prompted
- [ ] Wait ~2-3 minutes for completion

## ☑️ Post-Deployment Verification

- [ ] Check outputs: `terraform output`
- [ ] View summary: `terraform output deployment_summary`
- [ ] Export variables: `eval $(terraform output -raw export_commands)`
- [ ] Verify ACR exists: `az acr show --name $ACR_NAME`
- [ ] Login to ACR: `az acr login --name $ACR_NAME`
- [ ] List (empty) repos: `az acr repository list --name $ACR_NAME`

## ☑️ Push Snake Game

- [ ] Navigate to snake directory: `cd ~/Projects/browser-games/snake`
- [ ] Ensure Docker image exists: `docker images | grep snake-game`
- [ ] Tag for ACR: `docker tag snake-game:latest $ACR_LOGIN_SERVER/snake-game:latest`
- [ ] Push to ACR: `docker push $ACR_LOGIN_SERVER/snake-game:latest`
- [ ] Verify: `az acr repository list --name $ACR_NAME` (should show `snake-game`)
- [ ] Check tags: `az acr repository show-tags --name $ACR_NAME --repository snake-game`

## ☑️ Document Outputs

- [ ] Save ACR name: `echo $ACR_NAME` 
- [ ] Save ACR login server: `echo $ACR_LOGIN_SERVER`
- [ ] Save Resource Group: `echo $RESOURCE_GROUP`
- [ ] Save Container App Environment ID: `echo $CAE_ID`
- [ ] Optional: Save to file: `terraform output > terraform-outputs.txt`

## ☑️ Next Steps Ready

- [ ] ACR deployed and accessible
- [ ] Snake image pushed to ACR
- [ ] Environment variables exported
- [ ] Ready to create Snake Container App Terraform config
- [ ] Ready to deploy Snake to Container Apps

## 🐛 If Something Goes Wrong

### ACR name taken
- [ ] Try different name in `terraform.tfvars`
- [ ] Run `terraform apply` again

### Permission errors
- [ ] Check Azure role: `az role assignment list --assignee $(az account show --query user.name -o tsv)`
- [ ] Ensure you have Contributor or Owner

### Can't login to ACR
- [ ] Run: `az acr login --name $ACR_NAME`
- [ ] Check: `az acr show --name $ACR_NAME --query loginServer`

### Docker push fails
- [ ] Verify ACR login: `az acr login --name $ACR_NAME`
- [ ] Check image exists: `docker images`
- [ ] Verify tag format: `$ACR_LOGIN_SERVER/snake-game:latest`

## 📊 Expected Results

After successful deployment:

```
Resource Group:            arcade-rg (created)
ACR:                       yourarcadecr (created)
Container App Environment: cae-arcade-env (created)
Snake Image in ACR:        snake-game:latest (pushed)
Monthly Cost:              ~$5 (Basic SKU)
```

## ✅ Success Criteria

All of these should be true:

- [ ] `terraform apply` completed without errors
- [ ] ACR visible in Azure Portal
- [ ] Can login to ACR via CLI
- [ ] Snake image pushed successfully
- [ ] Snake image visible in ACR
- [ ] Environment variables exported
- [ ] No errors in any commands

---

**If all boxes are checked, you're ready to deploy Snake to Container Apps!** 🚀

Next: Create Snake Container App Terraform configuration
