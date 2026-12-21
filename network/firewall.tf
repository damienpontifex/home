data "unifi_firewall_zone" "internal" { name = "Internal" }
data "unifi_firewall_zone" "external" { name = "External" }
data "unifi_firewall_zone" "hotspot" { name = "Hotspot" }
data "unifi_firewall_zone" "gateway" { name = "Gateway" }

resource "unifi_firewall_zone" "quarantine" { name = "Quarantine" }
resource "unifi_firewall_zone" "untrusted_with_internet" { name = "Untrusted" }
resource "unifi_firewall_zone" "untrusted_no_internet" { name = "Untrusted (no internet)" }
resource "unifi_firewall_zone" "management" { name = "Management" }

resource "unifi_firewall_policy" "allow_internal_to_other_zones" {
  for_each = { for zone in [
    unifi_firewall_zone.untrusted_with_internet,
    unifi_firewall_zone.untrusted_no_internet,
  ] : zone.name => { id = zone.id } }

  name   = "Allow Internal ➝ ${each.key} zone"
  action = "ALLOW"
  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = data.unifi_firewall_zone.internal.id
  }
  destination = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = each.value.id
  }
  schedule = {
    mode = "ALWAYS"
  }
}

# locals {
#   # TODO: Likely invert this so we apply to all...then allow personal device only to access
#   gateway_filtered_zones = { for zone in [
#     data.unifi_firewall_zone.hotspot,
#     unifi_firewall_zone.untrusted_with_internet
#   ] : zone.name => { id = zone.id } }
# }
# resource "unifi_firewall_policy" "block_gateway_access" {
#   for_each = local.gateway_filtered_zones

#   name   = "Block ${each.key} to Management Interface"
#   action = "BLOCK"
#   ip_version = "BOTH"

#   source = {
#     matching_target    = "ANY"
#     port_matching_type = "ANY"
#     zone_id            = each.value.id
#   }

#   destination = {
#     matching_target    = "ANY"
#     port_matching_type = "SPECIFIC"
#     zone_id            = data.unifi_firewall_zone.gateway.id
#     port               = "22,80,443"
#   }

#   schedule = {
#     mode = "ALWAYS"
#   }
# }