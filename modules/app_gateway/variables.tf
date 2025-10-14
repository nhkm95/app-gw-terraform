variable "name"                   { type = string }
variable "resource_group"         { type = string }
variable "location"               { type = string }
variable "subnet_id"              { type = string } # dedicated subnet
variable "frontend_public_ip_name"{ 
  type = string
  default = null
}

variable "internal_only" {
  description = "Whether to create internal-only Application Gateway (no public IP)"
  type = bool
  default = false
}

variable "private_ip_address" {
  description = "Private IP address for internal frontend configuration"
  type = string
  default = null
}
variable "backend_port"           {
    type = number
    default = 80
}

variable "tags" {
  description = "Common tags to apply to all taggable resources"
  type        = map(string)
  default     = {}
}
