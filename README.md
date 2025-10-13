# Azure Application Gateway with VMs - Terraform

This Terraform project deploys an Azure Application Gateway with backend VMs, including a jump server for secure access.

## Architecture

- **Virtual Network** with 3 subnets (Application Gateway, App VMs, Jump server)
- **Application Gateway** with public IP for load balancing
- **App VM** (private) running nginx behind the Application Gateway
- **Jump VM** (public) for secure SSH access to private resources
- **Network Security Groups** with appropriate rules

## Project Structure

```
├── environment/
│   └── dev/                    # Development environment
│       ├── main.tf            # Main configuration
│       ├── variables.tf       # Variable definitions
│       ├── locals.tf          # Local values
│       ├── outputs.tf         # Output values
│       └── dev.tfvars         # Environment-specific values
└── modules/
    ├── app_gateway/           # Application Gateway module
    ├── network/               # VNet and subnets module
    ├── nsg/                   # Network Security Groups module
    └── virtual_machines/      # Virtual Machine module
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.5.0
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
- Azure subscription with appropriate permissions

## Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd app-gw-terraform
   ```

2. **Login to Azure**
   ```bash
   az login
   ```

3. **Configure variables**
   
   Copy and modify the `dev.tfvars` file with your specific values:
   ```bash
   cd environment/dev
   cp dev.tfvars.example dev.tfvars  # if example exists
   ```

   Required variables in `dev.tfvars`:
   ```hcl
   prefix             = "myapp"
   location           = "East US"
   rg_name           = "rg-myapp-dev"
   subscription_id    = "your-subscription-id"
   environment        = "dev"
   
   vnet_address_space = ["10.0.0.0/16"]
   subnet_appgw_cidr  = "10.0.1.0/24"
   subnet_app_cidr    = "10.0.2.0/24"
   subnet_jump_cidr   = "10.0.3.0/24"
   
   admin_username     = "azureuser"
   ssh_public_key     = "ssh-rsa AAAAB3NzaC1yc2E..."
   
   app_vm_size        = "Standard_B2s"
   jump_vm_size       = "Standard_B1s"
   app_private_ip     = "10.0.2.10"
   
   allowed_ssh_cidrs  = ["YOUR.PUBLIC.IP.ADDRESS/32"]
   ```

## Deployment

1. **Initialize Terraform**
   ```bash
   cd environment/dev
   terraform init
   ```

2. **Plan the deployment**
   ```bash
   terraform plan -var-file="dev.tfvars"
   ```

3. **Apply the configuration**
   ```bash
   terraform apply -var-file="dev.tfvars"
   ```

## Access

After deployment:

1. **Application Gateway**: Access your app via the Application Gateway public IP
2. **Jump Server**: SSH to the jump server using its public IP
3. **App Server**: SSH from jump server to app server using private IP

```bash
# Copy your private key to the jumphost so that you use it SSH into app server
scp -i ~/.ssh/<your private key> ~/.ssh/<your private key> azureuser@<your public ip>:/home/azureuser

# SSH to jump server
ssh -i ~/.ssh/<your private key> azureuser@<jump-server-public-ip>

# From jump server, SSH to app server
ssh azureuser@10.0.2.10
```

## Cleanup

To destroy all resources:
```bash
terraform destroy -var-file="dev.tfvars"
```

## Security Notes

- App VMs are in private subnets with no direct internet access
- NSG rules restrict traffic appropriately
- Update `allowed_ssh_cidrs` with your specific IP ranges
- Consider using Azure Bastion for enhanced security

## Customization

- Modify VM sizes in `dev.tfvars`
- Adjust subnet CIDRs as needed
- Add additional environments by creating new directories under `environment/`
- Extend modules for additional functionality