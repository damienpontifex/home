// Settings -> CyberSecure -> Content Filter
resource "unifi_content_filter" "ad_block" {
  name = "Ad Block"

  network_ids = [for network in unifi_network.this: network.id]
  categories = ["ADVERTISEMENT", "FAMILY"]
  schedule = {
    mode = "ALWAYS"
  }
}