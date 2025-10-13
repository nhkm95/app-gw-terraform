output "vnet_id"         { value = azurerm_virtual_network.this.id }
output "vnet_name"       { value = azurerm_virtual_network.this.name }
output "subnet_ids"      { value = { for k, s in azurerm_subnet.subnets : k => s.id } }
output "subnet_prefixes" { value = { for k, s in azurerm_subnet.subnets : k => s.address_prefixes[0] } }
