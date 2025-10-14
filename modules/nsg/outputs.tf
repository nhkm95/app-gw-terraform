output "nsg_ids" {
  description = "Map of NSG keys to their resource IDs"
  value = { for k, n in azurerm_network_security_group.this : k => n.id }
}

output "nsg_names" {
  description = "Map of NSG keys to their names"
  value = { for k, n in azurerm_network_security_group.this : k => n.name }
}

output "nsgs" {
  description = "Complete NSG resource objects"
  value = azurerm_network_security_group.this
}
