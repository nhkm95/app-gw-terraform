variable "resource_group" { type = string }
variable "location"       { type = string }

variable "nsgs" {
  description = "Map of NSG definitions and their rules/associations. Supports any number of NSGs with flexible rule configurations."
  type = map(object({
    name           = string
    rules_inbound  = optional(list(object({
      name                         = string
      priority                     = number
      access                       = string       # Allow | Deny
      protocol                     = string       # Tcp | Udp | Icmp | Esp | Ah | *
      source_port_ranges           = optional(list(string), ["*"])
      destination_port_ranges      = optional(list(string), ["*"])
      source_address_prefixes      = optional(list(string), ["*"])
      destination_address_prefixes = optional(list(string), ["*"])
      description                  = optional(string)
    })), [])
    rules_outbound = optional(list(object({
      name                         = string
      priority                     = number
      access                       = string       # Allow | Deny
      protocol                     = string       # Tcp | Udp | Icmp | Esp | Ah | *
      source_port_ranges           = optional(list(string), ["*"])
      destination_port_ranges      = optional(list(string), ["*"])
      source_address_prefixes      = optional(list(string), ["*"])
      destination_address_prefixes = optional(list(string), ["*"])
      description                  = optional(string)
    })), [])
    subnet_ids = optional(list(string), [])
    nic_ids    = optional(list(string), [])
  }))
}

variable "tags" {
  description = "Common tags to apply to all taggable resources"
  type        = map(string)
  default     = {}
}