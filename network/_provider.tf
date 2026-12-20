terraform {
  required_version = "1.17.2"

  required_providers {
    unifi = {
      source  = "ubiquiti-community/unifi"
      version = "~> 0.70.2"
    }
  }
}

// Provide `UNIFI_API_KEY` env variable from GUI at <api_url>/network/default/integrations
// https://registry.terraform.io/providers/ubiquiti-community/unifi/latest/docs
provider "unifi" {
  api_url         = "https://unifi.pontifex.dev"
  cloud_connector = false
}