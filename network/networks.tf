locals {
  site_cidr = "10.1.0.0/16"

  vlans = {
    # Default untagged network
    # catches anything not yet configured with port profile/automation
    # Gateway reachable for adoption
    Quarantine = {
      vlan                = 1
      firewall_zone_id    = unifi_firewall_zone.quarantine.id
      gateway_extra_ports = [8080, 3478, 10001] # adoption/inform
    }
    Management = {
      vlan                = 2
      internet_access     = true # Firmware updates
      firewall_zone_id    = unifi_firewall_zone.management.id
      gateway_extra_ports = [8080, 3478, 10001] # adoption/inform
    }
    Pontifex = {
      vlan                = 10
      reserve_first       = 20
      internet_access     = true
      network_isolation   = false
      firewall_zone_id    = data.unifi_firewall_zone.internal.id
      gateway_extra_ports = "full"
      multicast_dns       = true
    }
    Guest = {
      vlan              = 20
      reserve_first     = 6
      internet_access   = true
      network_isolation = false # Disabled as in the hotspot zone and get 400 if trying to enable it
      firewall_zone_id  = data.unifi_firewall_zone.hotspot.id
    }
    CCTV = {
      vlan                = 30
      reserve_first       = 50
      firewall_zone_id    = unifi_firewall_zone.untrusted_no_internet.id
      gateway_extra_ports = [7442, 7444, 7550, 7552] # UniFi protect
    }
    IoT = {
      vlan                = 40
      reserve_first       = 50
      internet_access     = true
      firewall_zone_id    = unifi_firewall_zone.untrusted_with_internet.id
      multicast_dns       = true
      gateway_extra_ports = [5353] # mDNS reflector
    }
    Kubernetes = {
      vlan                = 100
      reserve_first       = 6
      internet_access     = true
      firewall_zone_id    = unifi_firewall_zone.untrusted_with_internet.id
      gateway_extra_ports = [179] # bgp
    }
  }

  networks = {
    for k, v in local.vlans : k => merge(v, {
      cidr                 = cidrsubnet(local.site_cidr, 8, v.vlan)
      has_dhcp_reservation = lookup(v, "reserve_first", null) != null
    })
  }
}

resource "unifi_network" "this" {
  for_each = local.networks

  internet_access   = lookup(each.value, "internet_access", false)
  network_isolation = lookup(each.value, "network_isolation", true)
  dhcp_server = {
    start = each.value.has_dhcp_reservation ? cidrhost(each.value.cidr, each.value.reserve_first) : null
    # Reserve 254 for honeypot address
    stop = each.value.has_dhcp_reservation ? cidrhost(each.value.cidr, 253) : null
  }
  firewall_zone_id = lookup(each.value, "firewall_zone_id", null)
  ipv6 = {
    client_address_assignment = "slaac"
    interface_type            = "pd"
    pd = {
      auto_prefixid_enabled = true
      interface             = "wan"
    }
  }
  name          = each.key
  subnet        = "${cidrhost(each.value.cidr, 1)}/24"
  vlan          = each.value.vlan != 1 ? each.value.vlan : null
  multicast_dns = lookup(each.value, "multicast_dns", false)
}

resource "unifi_wan" "primary" {
  name = "Internet 1"

  // Starlink DHCP Configuration
  // https://starlink.com/to/support/article/afa36fff-1070-80b2-be96-eb6f78ef13be
  dhcpv6 = {
    wan_delegation_type = "pd"
    pd = {
      size = 56
    }
  }
  type    = "dhcp"
  type_v6 = "slaac"

  smartq = {
    enabled   = true
    down_rate = 100000
    up_rate   = 45000
  }
}
