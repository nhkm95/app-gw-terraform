locals {
  tags_publicip  = merge(var.tags, { Component = "PublicIP" })
  tags_appgw     = merge(var.tags, { Component = "AppGateway" })
}

resource "azurerm_public_ip" "this" {
  count               = var.internal_only ? 0 : 1
  name                = var.frontend_public_ip_name
  location            = var.location
  resource_group_name = var.resource_group
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags_publicip
}

resource "azurerm_application_gateway" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group

  sku {
    name = "Standard_v2"
    tier = "Standard_v2"
  }

  autoscale_configuration {
    min_capacity = 1
    max_capacity = 2
  }

  gateway_ip_configuration {
    name      = "gipconfig"
    subnet_id = var.subnet_id
  }

  frontend_ip_configuration {
    name                          = "feip"
    public_ip_address_id          = var.internal_only ? null : azurerm_public_ip.this[0].id
    private_ip_address_allocation = var.internal_only ? "Static" : null
    private_ip_address            = var.internal_only ? var.private_ip_address : null
    subnet_id                     = var.internal_only ? var.subnet_id : null
  }

  frontend_port {
    name = "port-80"
    port = 80
  }

  backend_address_pool {
    name = "be-pool"
  }

  backend_http_settings {
    name                  = "be-http"
    cookie_based_affinity = "Disabled"
    port                  = var.backend_port
    protocol              = "Http"
    request_timeout       = 30
    pick_host_name_from_backend_address = false
  }

  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "feip"
    frontend_port_name             = "port-80"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "rule-80"
    rule_type                  = "Basic"
    http_listener_name         = "http-listener"
    backend_address_pool_name  = "be-pool"
    backend_http_settings_name = "be-http"
    priority                   = 100
  }

  tags = local.tags_appgw
}