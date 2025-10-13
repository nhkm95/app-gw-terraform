output "id" { value = azurerm_application_gateway.this.id }

output "public_ip_address" {
  value = azurerm_public_ip.this.ip_address
}

output "backend_pool_id" {
  value = one([
    for p in azurerm_application_gateway.this.backend_address_pool : p.id
    if p.name == "be-pool"
  ])
}