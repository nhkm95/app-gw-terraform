variable "name"            { type = string }
variable "resource_group"  { type = string }
variable "location"        { type = string }
variable "address_space"   { type = list(string) }

variable "subnets" {
  description = "Map of subnet configurations"
  type = map(object({
    address_prefix = string
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = list(string)
    }))
  }))
}

variable "tags" {
  description = "Common tags to apply to all taggable resources"
  type        = map(string)
  default     = {}
}
