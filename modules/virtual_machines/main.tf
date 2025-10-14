locals {
  tags_nic      = merge(var.tags, { Component = "NIC" })
  tags_publicip = merge(var.tags, { Component = "PublicIP" })
  tags_vm       = merge(var.tags, { Component = "VM" })
}

resource "azurerm_network_interface" "nic" {
  name                = "${var.name}-nic"
  location            = var.location
  resource_group_name = var.resource_group

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.private_ip_static ? "Static" : "Dynamic"
    private_ip_address            = var.private_ip
    public_ip_address_id          = var.allocate_public_ip ? azurerm_public_ip.pip[0].id : null
  }

  tags = local.tags_nic
}

resource "azurerm_public_ip" "pip" {
  count               = var.allocate_public_ip ? 1 : 0
  name                = "${var.name}-pip"
  location            = var.location
  resource_group_name = var.resource_group
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags_publicip
}

resource "azurerm_linux_virtual_machine" "vm" {
  count               = var.os_type == "ubuntu" ? 1 : 0
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group
  size                = var.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [azurerm_network_interface.nic.id]
  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    name                 = "${var.name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  tags = local.tags_vm
}

resource "azurerm_windows_virtual_machine" "vm" {
  count               = var.os_type == "windows" ? 1 : 0
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [azurerm_network_interface.nic.id]

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter"
    version   = "latest"
  }

  os_disk {
    name                 = "${var.name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  tags = local.tags_vm
}


