locals {
  tags_nsg = merge(var.tags, { Component = "NSG" })

  rules_by_nsg = {
    for key, def in var.nsgs :
    key => concat(
      [for r in lookup(def, "rules_inbound",  []) : merge(r, { direction = "Inbound" })],
      [for r in lookup(def, "rules_outbound", []) : merge(r, { direction = "Outbound" })]
    )
  }
}

resource "azurerm_network_security_group" "this" {
  for_each            = var.nsgs
  name                = each.value.name
  location            = var.location
  resource_group_name = var.resource_group

  dynamic "security_rule" {
    for_each = lookup(local.rules_by_nsg, each.key, [])
    content {
      name        = security_rule.value.name
      priority    = security_rule.value.priority
      direction   = security_rule.value.direction
      access      = security_rule.value.access
      protocol    = security_rule.value.protocol
      description = lookup(security_rule.value, "description", null)

      # ----- PORTS: use singular when ["*"], plural otherwise -----
      source_port_range  = (
        length(lookup(security_rule.value, "source_port_ranges", ["*"])) == 1 &&
        lookup(security_rule.value, "source_port_ranges", ["*"])[0] == "*"
      ) ? "*" : null

      source_port_ranges = (
        length(lookup(security_rule.value, "source_port_ranges", ["*"])) == 1 &&
        lookup(security_rule.value, "source_port_ranges", ["*"])[0] == "*"
      ) ? null : lookup(security_rule.value, "source_port_ranges", ["*"])

      destination_port_range = (
        length(lookup(security_rule.value, "destination_port_ranges", ["*"])) == 1 &&
        lookup(security_rule.value, "destination_port_ranges", ["*"])[0] == "*"
      ) ? "*" : null

      destination_port_ranges = (
        length(lookup(security_rule.value, "destination_port_ranges", ["*"])) == 1 &&
        lookup(security_rule.value, "destination_port_ranges", ["*"])[0] == "*"
      ) ? null : lookup(security_rule.value, "destination_port_ranges", ["*"])

      # ----- ADDRESSES: use singular when ["*"], plural otherwise -----
      source_address_prefix = (
        length(lookup(security_rule.value, "source_address_prefixes", ["*"])) == 1 &&
        lookup(security_rule.value, "source_address_prefixes", ["*"])[0] == "*"
      ) ? "*" : null

      source_address_prefixes = (
        length(lookup(security_rule.value, "source_address_prefixes", ["*"])) == 1 &&
        lookup(security_rule.value, "source_address_prefixes", ["*"])[0] == "*"
      ) ? null : lookup(security_rule.value, "source_address_prefixes", ["*"])

      destination_address_prefix = (
        length(lookup(security_rule.value, "destination_address_prefixes", ["*"])) == 1 &&
        lookup(security_rule.value, "destination_address_prefixes", ["*"])[0] == "*"
      ) ? "*" : null

      destination_address_prefixes = (
        length(lookup(security_rule.value, "destination_address_prefixes", ["*"])) == 1 &&
        lookup(security_rule.value, "destination_address_prefixes", ["*"])[0] == "*"
      ) ? null : lookup(security_rule.value, "destination_address_prefixes", ["*"])
    }
  }

  tags = local.tags_nsg
}

# Association lists turned into stable maps
locals {
  subnet_assoc_list = flatten([
    for nsg_key, def in var.nsgs : [
      for idx, sid in tolist(lookup(def, "subnet_ids", [])) : {
        key       = "${nsg_key}-subnet-${idx}"
        nsg_key   = nsg_key
        subnet_id = sid
      }
    ]
  ])

  nic_assoc_list = flatten([
    for nsg_key, def in var.nsgs : [
      for idx, nid in tolist(lookup(def, "nic_ids", [])) : {
        key     = "${nsg_key}-nic-${idx}"
        nsg_key = nsg_key
        nic_id  = nid
      }
    ]
  ])
}

resource "azurerm_subnet_network_security_group_association" "subnet" {
  for_each = { for a in local.subnet_assoc_list : a.key => a }
  subnet_id                 = each.value.subnet_id
  network_security_group_id = azurerm_network_security_group.this[each.value.nsg_key].id
}

resource "azurerm_network_interface_security_group_association" "nic" {
  for_each = { for a in local.nic_assoc_list : a.key => a }
  network_interface_id      = each.value.nic_id
  network_security_group_id = azurerm_network_security_group.this[each.value.nsg_key].id
}
