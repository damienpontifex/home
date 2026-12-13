data "unifi_firewall_zone" "internal" { name = "Internal" }
data "unifi_firewall_zone" "external" { name = "External" }
data "unifi_firewall_zone" "hotspot" { name = "Hotspot" }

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