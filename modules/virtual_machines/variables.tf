variable "name"              { type = string }
variable "resource_group"    { type = string }
variable "location"          { type = string }
variable "subnet_id"         { type = string }

variable "vm_size"           {
    type = string
    default = "Standard_B2s"
}
variable "admin_username"    {
    type = string
    default = "azureuser"
}

variable "ssh_public_key"    { type = string }
variable "allocate_public_ip"{
    type = bool
    default = false
}

variable "private_ip_static" {
    type = bool
    default = true
}

variable "private_ip"        {
    type = string
    default = null
}

variable "tags" {
  description = "Common tags to apply to all taggable resources"
  type        = map(string)
  default     = {}
}
