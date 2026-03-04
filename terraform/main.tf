terraform {
  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "3.0.2-rc04"
    }
    talos = {
      source  = "siderolabs/talos"
      version = "0.7.1"
    }
  }
}

provider "proxmox" {
  pm_api_url          = "https://192.168.1.220:8006/api2/json"
  pm_api_token_id     = "terraform-prov@pve!mytoken"
  pm_api_token_secret = "d4d83d12-8393-49da-a43b-026f04e55f4e"
  pm_tls_insecure     = true
}

provider "talos" {}
