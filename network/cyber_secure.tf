// Settings -> CyberSecure -> Content Filter
resource "unifi_content_filter" "ad_block" {
  name = "Ad Block"

  network_ids = [for network in unifi_network.this : network.id]
  categories  = ["ADVERTISEMENT", "FAMILY"]
  schedule = {
    mode = "ALWAYS"
  }
}

// Settings -> CyberSecure -> Threat Management
resource "unifi_setting" "encrypted_dns" {
  doh = {
    server_names = ["cloudflare-security", "cloudflare-security-ipv6"]
  }
}

resource "unifi_setting" "dpi" {
  // Device and Traffic
  dpi = {
    enabled                = true
    fingerprinting_enabled = true
  }
}

resource "unifi_setting" "ips" {
  ips = {
    ips_mode = "ips"
    enabled_categories = [
      "botcc",
      "ciarmy",
      "compromised",
      "dark-web-blocker-list",
      "dshield",
      "emerging-activex",
      "emerging-exploit",
      "emerging-malware",
      "emerging-misc",
      "emerging-mobile",
      "emerging-rpc",
      "emerging-shellcode",
      "emerging-useragent",
      "emerging-worm",
      "malicious-hosts",
      "tor"
    ]
    enabled_networks                        = [for network in unifi_network.this : network.id]
    memory_optimized                        = true
    content_filtering_blocking_page_enabled = true
    honeypot_enabled                        = true

    honeypot = [for network in unifi_network.this : {
      network_id = network.id
      ip_address = cidrhost(network.subnet, 254)
      version    = "v4"
    }]
  }
}

resource "unifi_setting" "region_blocking" {
  usg = {
    geo_ip_filtering = {
      traffic_direction = "both"
      countries         = "RU,CN,IR,IQ,KP,UA"
      block             = "block"
      enabled           = true
    }
  }
}

//
# Turn Wireless Meshing off on a fully wired site. Besides freeing the standby
# mesh radio, this doubles the per-band SSID budget: with meshing on, APs
# reserve a hidden backhaul SSID and allow 4 SSIDs per band instead of 8, so a
# site rebuilt from code can otherwise fail to create its fifth WLAN. The
# controller-generated mesh SSID and pre-shared key are left untouched.
resource "unifi_setting" "wired_site" {
  connectivity = {
    enabled = false
  }
}

resource "unifi_setting" "speedtest" {
  auto_speedtest = {
    enabled   = true
    cron_expr = "0 19 * * *"
  }
}

# resource "unifi_setting" "radio_ai" {
#   radio_ai = {
#     enabled                         = true
#     optimize                        = ["channel"]
#     auto_channel_presets_type       = "maximum_speed"
#     auto_adjust_channels_to_country = true
#     cron_expr                       = "0 3 * * *"
#   }
# }

resource "unifi_setting" "mgmt" {
  mgmt = {
    auto_upgrade = {
      enabled = true
      hour    = 3
    }
    wifiman_enabled          = true
    direct_connect_enabled   = false
    debug_tools_enabled      = false
    advanced_feature_enabled = true
    unifi_idp_enabled        = true
    ssh = {
      enabled = false
    }
  }
}