# AKS Demo Deployment with Terraform

Automated Azure Kubernetes Service (AKS) deployment with three demo applications.

## 📦 What Gets Deployed

### Infrastructure
- **AKS Cluster**: 2-node Kubernetes cluster (1.33.3)
- **Azure Container Registry**: For custom container images
- **Resource Group**: All resources in eastus region

### Applications (Auto-deployed)
1. **Nginx Demo** - Basic web server (3 replicas)
2. **Azure Vote App** - Interactive voting with Redis backend
3. **2048 Game** - Addictive tile puzzle game (2 replicas)

## 🚀 Quick Start

### Prerequisites
```bash
# Install required tools
az login
terraform --version  # Need v1.0+
kubectl version      # Will use after deployment
```

### Deploy Everything
```bash
cd ~/aks_apps01/terraform
terraform init
terraform apply --auto-approve
```

**Deployment time**: ~5-7 minutes

### Get Your App URLs
```bash
export KUBECONFIG=~/aks_apps01/terraform/kubeconfig

# Watch until EXTERNAL-IPs appear
kubectl get svc --watch

# Or get all LoadBalancer services
kubectl get svc --field-selector spec.type=LoadBalancer
```

Open the EXTERNAL-IPs in your browser! 🎉

## 📂 Project Structure
```
~/aks_apps01/
├── apps/
│   ├── nginx-demo.yaml      # Basic nginx deployment
│   ├── azure-vote.yaml      # Voting app with Redis
│   └── game-2048.yaml       # 2048 puzzle game
├── terraform/
│   ├── main.tf              # Main infrastructure + app deployment
│   ├── variables.tf         # Variable definitions
│   ├── terraform.tfvars     # Your config values
│   ├── output.tf            # Outputs and status info
│   └── providers.tf         # Azure provider config
└── README.md
```

## 🎮 Demo Apps Overview

### 1. Nginx Demo (`demo-service`)
- **What**: Simple nginx web server
- **Replicas**: 3 (for load balancing demo)
- **Use case**: Basic connectivity test

### 2. Azure Vote (`azure-vote-front`)
- **What**: Interactive voting app (Cats vs Dogs)
- **Backend**: Redis for vote storage
- **Use case**: Multi-container pod demo

### 3. 2048 Game (`game-2048-service`)
- **What**: Browser-based puzzle game
- **Replicas**: 2
- **Use case**: Fun demo that people actually use!

## 💡 Cool Commands to Try

### Scaling
```bash
# Scale the game to handle more players
kubectl scale deployment game-2048 --replicas=10

# Scale nginx
kubectl scale deployment demo-app --replicas=5
```

### Monitoring
```bash
# Watch pods in real-time
kubectl get pods --watch

# Check resource usage
kubectl top nodes
kubectl top pods

# See all pods across namespaces
kubectl get pods --all-namespaces
```

### Logs & Debugging
```bash
# Follow game logs
kubectl logs -l app=game-2048 --follow

# Check voting app
kubectl logs -l app=azure-vote-front --tail=100

# Describe a pod for troubleshooting
kubectl describe pod <pod-name>
```

### Load Balancer Status
```bash
# Get all external IPs
kubectl get svc -o wide

# Watch for IP assignment
kubectl get svc game-2048-service --watch
```

## 🔧 Customization

### Change App Replicas
Edit the YAML files in `apps/` directory:
```yaml
spec:
  replicas: 5  # Change this number
```
Then reapply:
```bash
kubectl apply -f apps/game-2048.yaml
```

### Modify Cluster Size
Edit `terraform/terraform.tfvars`:
```hcl
system_node_count   = 3  # Add more nodes
```
Then:
```bash
terraform apply
```

### Add More Apps
1. Create new YAML in `apps/` directory
2. Add to `main.tf` null_resource provisioner:
```hcl
kubectl apply -f ${path.root}/../apps/your-new-app.yaml
```

## 🗑️ Cleanup

**Delete everything** (stops all Azure charges):
```bash
cd ~/aks_apps01/terraform
terraform destroy --auto-approve
```

**Cost warning**: AKS cluster costs ~$145/month if left running

## 📊 Terraform Outputs

After deployment, Terraform shows:
- AKS cluster ID and FQDN
- ACR login server
- Node resource group
- Detailed app deployment instructions

## 🐛 Troubleshooting

### Pods stuck in Pending
```bash
kubectl describe pod <pod-name>
# Look for scheduling errors
```

### LoadBalancer stuck in Pending
```bash
kubectl describe service <service-name>
# Check for quota or networking issues
```

### Can't connect to cluster
```bash
export KUBECONFIG=~/aks_apps01/terraform/kubeconfig
kubectl get nodes
```

### Apps not deploying
```bash
# Check the null_resource logs during terraform apply
# Or manually deploy
kubectl apply -f apps/
```

## 🎯 Next Steps

- Deploy your own custom app
- Set up CI/CD with GitHub Actions
- Add monitoring with Azure Monitor
- Implement autoscaling
- Add Ingress controller for path-based routing

## 📚 Resources

- [AKS Documentation](https://docs.microsoft.com/en-us/azure/aks/)
- [Kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Terraform AKS Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster)

---

**Made with ❤️  for learning Kubernetes and Infrastructure as Code**
