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
    honeypot_enabled                        = false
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