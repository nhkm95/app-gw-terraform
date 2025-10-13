output "nsg_ids" {
  value = { for k, n in azurerm_network_security_group.this : k => n.id }
}
