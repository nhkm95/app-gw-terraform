variable "prefix"              { type = string }
variable "location"            { type = string }

variable "rg_name" {
    type = string
}

variable "subscription_id"     { type = string }    

variable "vnet_address_space"  { type = list(string) }
variable "subnet_appgw_cidr"   { type = string }
variable "subnet_app_cidr"     { type = string }
variable "subnet_jump_cidr"    { type = string }

variable "admin_username"      { type = string }
variable "ssh_public_key"      { type = string }

variable "app_vm_size"         { type = string }
variable "jump_vm_size"        { type = string }

# variable "app_private_ip"      { type = string }
variable "appgw_private_ip"     { 
  description = "Private IP for internal Application Gateway"
  type = string
}

# Used to build jump NSG inbound rules
variable "allowed_rdp_cidrs"   { type = list(string) }

# VM OS types
variable "app_vm_os_type" {
  description = "OS type for app VM: ubuntu or windows"
  type        = string
  default     = "ubuntu"
}

variable "jump_vm_os_type" {
  description = "OS type for jump VM: ubuntu or windows"
  type        = string
  default     = "ubuntu"
}

variable "admin_password" {
  description = "Admin password for Windows VMs"
  type        = string
  default     = null
  sensitive   = true
}

variable "environment" {
  description = "Environment name (e.g., dev, prod)"
  type        = string
}

