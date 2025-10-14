output "id" { value = azurerm_application_gateway.this.id }

output "public_ip_address" {
  value = var.internal_only ? null : azurerm_public_ip.this[0].ip_address
}

output "private_ip_address" {
  value = var.internal_only ? var.private_ip_address : null
}

output "backend_pool_id" {
  value = one([
    for p in azurerm_application_gateway.this.backend_address_pool : p.id
    if p.name == "be-pool"
  ])
}