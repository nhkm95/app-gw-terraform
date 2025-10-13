terraform {
  required_version = ">= 1.5.0"
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# ----- Network (no NSGs here) -----
module "network" {
  source         = "../../modules/network"
  name           = "${var.prefix}-vnet"
  location       = var.location
  resource_group = var.rg_name
  address_space  = var.vnet_address_space

  subnets = {
    appgw = { address_prefix = var.subnet_appgw_cidr }
    app   = { address_prefix = var.subnet_app_cidr }
    jump  = { address_prefix = var.subnet_jump_cidr }
  }

  tags = local.common_tags
}

# ----- VMs -----
module "vm_app" {
  source             = "../../modules/virtual_machines"
  name               = "${var.prefix}-appvm"
  location           = var.location
  resource_group     = var.rg_name
  subnet_id          = module.network.subnet_ids["app"]
  vm_size            = var.app_vm_size
  admin_username     = var.admin_username
  ssh_public_key     = var.ssh_public_key
  allocate_public_ip = false
  private_ip_static  = true
  private_ip         = var.app_private_ip
  tags               = local.common_tags
}

module "vm_jump" {
  source             = "../../modules/virtual_machines"
  name               = "${var.prefix}-jumpvm"
  location           = var.location
  resource_group     = var.rg_name
  subnet_id          = module.network.subnet_ids["jump"]
  vm_size            = var.jump_vm_size
  admin_username     = var.admin_username
  ssh_public_key     = var.ssh_public_key
  allocate_public_ip = true
  private_ip_static  = false
  tags               = local.common_tags
}

# ----- Application Gateway -----
module "appgw" {
  source                  = "../../modules/app_gateway"
  name                    = "${var.prefix}-agw"
  location                = var.location
  resource_group          = var.rg_name
  subnet_id               = module.network.subnet_ids["appgw"]
  frontend_public_ip_name = "${var.prefix}-agw-pip"
  backend_port            = 80
  tags                    = local.common_tags
}

# Attach App VM NIC to AppGW backend pool
resource "azurerm_network_interface_application_gateway_backend_address_pool_association" "app_nic_to_pool" {
  network_interface_id    = module.vm_app.nic_id
  ip_configuration_name   = module.vm_app.nic_ip_config_name
  backend_address_pool_id = module.appgw.backend_pool_id
}

# NSGs
locals {
  app_inbound_rules = [
    {
      name                         = "Allow-HTTP-From-AppGW"
      priority                     = 100
      access                       = "Allow"
      protocol                     = "Tcp"
      source_port_ranges           = ["*"]      # ANY source port → module converts to singular "*"
      destination_port_ranges      = ["80"]
      source_address_prefixes      = [module.network.subnet_prefixes["appgw"]]
      destination_address_prefixes = ["*"]
      description                  = "App HTTP only from AppGW subnet"
    }
  ]

  jump_inbound_rules = [
    for cidr in var.allowed_ssh_cidrs : {
      name                         = "Allow-SSH-${replace(cidr, "/", "-")}"
      priority                     = 200 + index(var.allowed_ssh_cidrs, cidr)
      access                       = "Allow"
      protocol                     = "Tcp"
      source_port_ranges           = ["*"]      # ANY source port
      destination_port_ranges      = ["22"]
      source_address_prefixes      = [cidr]
      destination_address_prefixes = ["*"]
      description                  = "SSH from ${cidr}"
    }
  ]

  nsgs = {
    app = {
      name           = "${var.prefix}-app-nsg"
      rules_inbound  = local.app_inbound_rules
      rules_outbound = []
      subnet_ids     = [module.network.subnet_ids["app"]]
      nic_ids        = []
    }
    jump = {
      name           = "${var.prefix}-jump-nsg"
      rules_inbound  = local.jump_inbound_rules
      rules_outbound = []
      subnet_ids     = [module.network.subnet_ids["jump"]]
      nic_ids        = []
    }
  }
}

module "nsg" {
  source         = "../../modules/nsg"
  location       = var.location
  resource_group = var.rg_name
  nsgs           = local.nsgs
  tags           = local.common_tags
}

# Tiny bootstrap for demo app
resource "azurerm_virtual_machine_extension" "app_httpd" {
  name                 = "${var.prefix}-appvm-init"
  virtual_machine_id   = module.vm_app.vm_id
  publisher            = "Microsoft.Azure.Extensions"
  type                 = "CustomScript"
  type_handler_version = "2.1"

  settings = jsonencode({
    "commandToExecute" = "bash -lc 'sudo apt-get update && sudo apt-get -y install nginx && echo Hello_from_${var.prefix} > /var/www/html/index.nginx-debian.html && sudo systemctl enable --now nginx'"
  })
}

