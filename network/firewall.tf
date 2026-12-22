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

  name       = "Allow Internal zone ➝ ${each.key} zone"
  action     = "ALLOW"
  ip_version = "BOTH"
  protocol   = "all"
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
  create_allow_respond = true
  schedule = {
    mode = "ALWAYS"
  }
}

locals {
  dns_port           = 53
  dhcp_port          = 67
  ntp_port           = 123
  gateway_base_ports = [local.dns_port, local.dhcp_port, local.ntp_port]
}
resource "unifi_firewall_policy" "block_gateway_access" {
  for_each = {
    for k, v in local.networks : k => v
    if lookup(v, "gateway_extra_ports", "restricted") != "full"
  }

  name       = "Block ${each.key} network ➝ Gateway (except allowlist)"
  action     = "BLOCK"
  ip_version = "BOTH"
  protocol   = "tcp_udp"

  destination = {
    zone_id              = data.unifi_firewall_zone.gateway.id
    matching_target      = "ANY"
    port_matching_type   = "SPECIFIC"
    port                 = join(",", concat(local.gateway_base_ports, lookup(each.value, "gateway_extra_ports", [])))
    match_opposite_ports = true
  }

  source = {
    zone_id         = each.value.firewall_zone_id
    matching_target = "NETWORK"
    network_ids     = [unifi_network.this[each.key].id]
  }

  schedule = {
    mode = "ALWAYS"
  }
}

resource "unifi_setting" "mdns" {
  mdns = {
    enabled_for             = "some"
    enabled_for_network_ids = [for name, network in local.networks : unifi_network.this[name].id if lookup(network, "multicast_dns", false)]
    mode                    = "custom"
    predefined_services     = ["apple_airPlay", "matter_network", "homeKit"]
  }
}

resource "unifi_firewall_policy" "no_internet" {
  for_each = { for zone in [
    unifi_firewall_zone.quarantine,
    unifi_firewall_zone.untrusted_no_internet,
  ] : zone.name => zone.id }

  name       = "Block ${each.key} zone ➝ External"
  action     = "BLOCK"
  ip_version = "BOTH"
  protocol   = "all"
  logging    = true

  source = {
    zone_id            = each.value
    matching_target    = "ANY"
    port_matching_type = "ANY"
  }

  destination = {
    zone_id            = data.unifi_firewall_zone.external.id
    matching_target    = "ANY"
    port_matching_type = "ANY"
  }

  schedule = {
    mode = "ALWAYS"
  }
}