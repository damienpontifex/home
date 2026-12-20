data "unifi_firewall_zone" "internal" { name = "Internal" }
data "unifi_firewall_zone" "external" { name = "External" }
data "unifi_firewall_zone" "hotspot" { name = "Hotspot" }
data "unifi_firewall_zone" "gateway" { name = "Gateway" }

resource "unifi_firewall_zone" "internal_untrusted" {
  name = "Internal (Untrusted)"
}

resource "unifi_firewall_policy" "allow_internal_to_untrusted_zone" {
  name   = "Allow Internal ➝ Untrusted zone"
  action = "ALLOW"
  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = data.unifi_firewall_zone.internal.id
  }
  destination = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.internal_untrusted.id
  }
  schedule = {
    mode = "ALWAYS"
  }
}

locals {
  gateway_filtered_zones = { for zone in [
    data.unifi_firewall_zone.hotspot,
    unifi_firewall_zone.internal_untrusted
  ] : zone.name => { id = zone.id } }
}
resource "unifi_firewall_policy" "block_gateway_access" {
  for_each = local.gateway_filtered_zones

  name   = "Block ${each.key} to Management Interface"
  action = "BLOCK"

  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = each.value.id
  }

  destination = {
    matching_target    = "ANY"
    port_matching_type = "SPECIFIC"
    zone_id            = data.unifi_firewall_zone.gateway.id
    port               = "22,80,443"
  }

  schedule = {
    mode = "ALWAYS"
  }
}