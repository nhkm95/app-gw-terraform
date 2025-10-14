output "nic_id" {
    value = azurerm_network_interface.nic.id
}

output "nic_ip_config_name" {
    value = "ipconfig1"
}

output "private_ip" {
    value = azurerm_network_interface.nic.ip_configuration[0].private_ip_address
}

output "public_ip" {
    value = var.allocate_public_ip ? azurerm_public_ip.pip[0].ip_address : null
}

output "vm_id" {
    value = var.os_type == "ubuntu" ? azurerm_linux_virtual_machine.vm[0].id : azurerm_windows_virtual_machine.vm[0].id
}