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

variable "app_private_ip"      { type = string }

# Used to build jump NSG inbound rules
variable "allowed_ssh_cidrs"   { type = list(string) }

variable "environment" {
  description = "Environment name (e.g., dev, prod)"
  type        = string
}
