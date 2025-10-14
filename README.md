# Azure Internal Application Gateway with VMs - Terraform

This Terraform project deploys an internal Azure Application Gateway with backend VMs and a Windows jump server for secure access.

## Architecture

- **Virtual Network** with 3 subnets (Application Gateway, App VMs, Jump server)
- **Internal Application Gateway** with private IP for internal load balancing
- **App VM** (private) running nginx behind the Application Gateway
- **Windows Jump VM** (public) for secure RDP access to private resources
- **Network Security Groups** with appropriate rules
- **Subnet delegation** for Application Gateway requirements

## Project Structure

```
├── infra/                      # Infrastructure configuration
│   ├── main.tf                # Main configuration
│   ├── variables.tf           # Variable definitions
│   ├── locals.tf              # Local values
│   ├── outputs.tf             # Output values
│   ├── providers.tf           # Terraform and provider config
│   └── backend.hcl            # Backend configuration
├── env/
│   └── dev/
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

3. **Setup Remote Backend (Optional but Recommended)**
   
   Create Azure Storage for Terraform state:
   ```bash
   # Create resource group for state storage
   az group create --name rg-terraform-state --location "East US"
   
   # Create storage account (replace XXXXX with unique suffix)
   az storage account create \
     --resource-group rg-terraform-state \
     --name tfstateXXXXX \
     --sku Standard_LRS \
     --encryption-services blob
   
   # Create container
   az storage container create \
     --name tfstate \
     --account-name tfstateXXXXX
   ```
   
   Update `infra/backend.hcl` with your storage account name.

4. **Configure variables**
   
   Create and modify the `env/dev/dev.tfvars` file:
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
   admin_password     = "YourSecurePassword123!"
   
   app_vm_size        = "Standard_B2s"
   jump_vm_size       = "Standard_B1s"
   app_vm_os_type     = "ubuntu"
   jump_vm_os_type    = "windows"
   
   app_private_ip     = "10.0.2.10"
   appgw_private_ip   = "10.0.1.10"
   
   allowed_rdp_cidrs  = ["YOUR.PUBLIC.IP.ADDRESS/32"]
   ```

## Deployment

1. **Initialize Terraform**
   ```bash
   cd infra
   # With remote backend
   terraform init -backend-config="backend.hcl"
   
   # Or without remote backend (local state)
   terraform init
   ```

2. **Plan the deployment**
   ```bash
   terraform plan -var-file="../env/dev/dev.tfvars"
   ```

3. **Apply the configuration**
   ```bash
   terraform apply -var-file="../env/dev/dev.tfvars"
   ```

## Access

After deployment:

1. **Application Gateway**: Access your app via the Application Gateway private IP (internal only)
2. **Jump Server**: RDP to the Windows jump server using its public IP
3. **App Server**: SSH from jump server to app server using private IP

```bash
# RDP to Windows jump server
mstsc /v:<jump-server-public-ip>

# From jump server, SSH to app server (if needed)
ssh azureuser@10.0.2.10
```

## Key Features

### Internal Application Gateway
- **Private IP only**: No public internet exposure
- **Subnet delegation**: Automatically configured for Application Gateway
- **Load balancing**: Distributes traffic to backend app VMs

### Multi-OS Support
- **Ubuntu VMs**: For application servers
- **Windows VMs**: For jump servers with RDP access
- **Flexible configuration**: Choose OS type per VM

### Security
- **Private subnets**: App VMs have no direct internet access
- **NSG rules**: Restrict traffic appropriately
- **RDP access**: Controlled via allowed IP ranges
- **Internal traffic**: Application Gateway to app VMs only

## Cleanup

To destroy all resources:
```bash
terraform destroy -var-file="../env/dev/dev.tfvars"
```

## Customization

- **VM sizes**: Modify in `dev.tfvars`
- **OS types**: Choose `ubuntu` or `windows` per VM
- **Network ranges**: Adjust subnet CIDRs as needed
- **Additional environments**: Create new directories under `env/`
- **Security rules**: Modify NSG rules in `main.tf`

## Troubleshooting

- **Subnet delegation errors**: Ensure Application Gateway subnet has proper delegation
- **RDP access**: Verify your public IP is in `allowed_rdp_cidrs`
- **Internal connectivity**: Check NSG rules allow traffic from Application Gateway subnet