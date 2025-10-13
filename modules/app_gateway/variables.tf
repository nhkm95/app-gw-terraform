variable "name"                   { type = string }
variable "resource_group"         { type = string }
variable "location"               { type = string }
variable "subnet_id"              { type = string } # dedicated subnet
variable "frontend_public_ip_name"{ type = string }
variable "backend_port"           {
    type = number
    default = 80
}

variable "tags" {
  description = "Common tags to apply to all taggable resources"
  type        = map(string)
  default     = {}
}
