# resource "unifi_bgp" "raw" {
#   description      = "Cilium BGP"
#   enabled          = true
#   upload_file_name = "bgp.conf"

#   // TODO: Handle IPv6
#   config = <<EOF
# router bgp 64512
#  bgp router-id ${cidrhost(unifi_network.this["Kubernetes"].subnet, 1)}
#  no bgp ebgp-requires-policy

#  ! Create a pool for dynamic neighbors
#  neighbor CILIUM peer-group
#  neighbor CILIUM remote-as 64513
#  neighbor CILIUM soft-reconfiguration inbound

#  ! Dynamically accept any BGP peer coming from your local subnet
#  bgp listen range ${cidrsubnet(local.site_cidr, 8, 101)} peer-group CILIUM

#  address-family ipv4 unicast
#   neighbor CILIUM activate
#  exit-address-family
# EOF
# }

resource "unifi_bgp" "structured" {
  description = "BGP"
  enabled     = true

  asn       = 64512
  router_id = cidrhost(unifi_network.this["Kubernetes"].subnet, 1)

  peers = [
    {
      name        = "CILIUM"
      remote_as   = 64513
      description = "Cilium peer group"
      networks    = [cidrsubnet(local.site_cidr, 8, 101)] // , "fd00:10::/64"]
    },
  ]
}