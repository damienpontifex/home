import {
  to = unifi_wan.primary
  id = "name=Internet 1"
}

import {
  to = unifi_network.this["Management"]
  id = "name=Management"
}

import {
  to = unifi_network.this["Quarantine"]
  id = "name=Quarantine"
}

import {
  to = unifi_network.this["Pontifex"]
  id = "name=Pontifex"
}

import {
  to = unifi_network.this["IoT"]
  id = "name=IoT"
}

import {
  to = unifi_network.this["CCTV"]
  id = "name=CCTV"
}

import {
  to = unifi_network.this["Kubernetes"]
  id = "name=Kubernetes"
}

import {
  to = unifi_network.this["Guest"]
  id = "name=Guest"
}

import {
  to = unifi_firewall_zone.untrusted_with_internet
  id = "e87e3085-2a30-4d39-a985-8557df910f2d"
}

import {
  to = unifi_content_filter.ad_block
  id = "6f5747bf-0bc5-4d72-83cf-33267496356b"
}

import {
  to = unifi_bgp.structured
  id = "3f04a8a2-a935-4ed5-a4a5-5914c1f4bd4e"
}

import {
  to = unifi_dns_record.unifi
  id = "7cebe7d3-67ee-451e-84dd-041c4913c2f8"
}

# When loading portal, look in web inspector -> network -> setting request
# Use the "<site>:<key>" for each setting
import {
  to = unifi_setting.dpi
  id = "default:dpi"
}

import {
  to = unifi_setting.ips
  id = "default:ips"
}

import {
  to = unifi_setting.encrypted_dns
  id = "default:doh"
}

import {
  to = unifi_setting.region_blocking
  id = "default:usg_geo"
}

import {
  to = unifi_setting.wired_site
  id = "default:connectivity"
}

import {
  to = unifi_setting.speedtest
  id = "default:auto_speedtest"
}

# import {
#   to = unifi_setting.radio_ai
#   id = "default:radio_ai"
# }

import {
  to = unifi_setting.mgmt
  id = "default:mgmt"
}

import {
  to = unifi_setting.mdns
  id = "default:mdns"
}