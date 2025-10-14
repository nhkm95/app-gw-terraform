variable "name" {
    type = string
}

variable "resource_group" {
    type = string
}

variable "location" {
    type = string
}

variable "subnet_id" {
    type = string
}

variable "vm_size" {
    type = string
    default = "Standard_B2s"
}

variable "admin_username" {
    type = string
    default = "azureuser"
}

variable "ssh_public_key" {
    type = string
    default = null
}

variable "admin_password" {
    type = string
    default = null
    sensitive = true
}

variable "os_type" {
    description = "Operating system type: ubuntu or windows"
    type = string
    default = "ubuntu"
    validation {
        condition = contains(["ubuntu", "windows"], var.os_type)
        error_message = "OS type must be either 'ubuntu' or 'windows'."
    }
}

variable "allocate_public_ip" {
    type = bool
    default = false
}

variable "private_ip_static" {
    type = bool
    default = true
}

variable "private_ip" {          
    type = string
    default = null
}

variable "tags" {
    description = "Common tags to apply to all taggable resources"
    type        = map(string)
    default     = {}
}