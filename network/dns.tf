resource "unifi_dns_record" "unifi" {
  name        = "unifi.pontifex.dev"
  record_type = "A"
  # Only want it accessible from internal zone
  # so make it the gateway address of the trusted zone
  value = cidrhost(unifi_network.this["Pontifex"].subnet, 1)
}