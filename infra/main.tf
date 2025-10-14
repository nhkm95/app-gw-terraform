# ----- Network (no NSGs here) -----
module "network" {
  source         = "../modules/network"
  name           = "${var.prefix}-vnet"
  location       = var.location
  resource_group = var.rg_name
  address_space  = var.vnet_address_space

  subnets = {
    appgw = {
      address_prefix = var.subnet_appgw_cidr
      delegation = {
        name         = "appgw-delegation"
        service_name = "Microsoft.Network/applicationGateways"
        actions      = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
    app   = {
      address_prefix = var.subnet_app_cidr
    }
    jump  = {
      address_prefix = var.subnet_jump_cidr
    }
  }

  tags = local.common_tags
}

# # ----- VMs -----
module "vm_app" {
  source             = "../../modules/virtual_machines"
  name               = "${var.prefix}-appvm"
  location           = var.location
  resource_group     = var.rg_name
  subnet_id          = module.network.subnet_ids["app"]
  vm_size            = var.app_vm_size
  admin_username     = var.admin_username
  ssh_public_key     = var.ssh_public_key
  admin_password     = var.admin_password
  os_type            = var.app_vm_os_type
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
  admin_password     = var.admin_password
  os_type            = var.jump_vm_os_type
  allocate_public_ip = true
  private_ip_static  = false
  tags               = local.common_tags
}

#----- Application Gateway -----
module "appgw" {
  source             = "../modules/app_gateway"
  name               = "${var.prefix}-agw"
  location           = var.location
  resource_group     = var.rg_name
  subnet_id          = module.network.subnet_ids["appgw"]
  internal_only      = true
  private_ip_address = var.appgw_private_ip
  backend_port       = 80
  tags               = local.common_tags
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
    for cidr in var.allowed_rdp_cidrs : {
      name                         = "Allow-RDP-${replace(cidr, "/", "-")}"
      priority                     = 200 + index(var.allowed_rdp_cidrs, cidr)
      access                       = "Allow"
      protocol                     = "Tcp"
      source_port_ranges           = ["*"]
      destination_port_ranges      = ["3389"]
      source_address_prefixes      = [cidr]
      destination_address_prefixes = ["*"]
      description                  = "RDP from ${cidr}"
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