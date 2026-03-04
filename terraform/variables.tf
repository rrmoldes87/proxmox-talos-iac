variable "proxmox_nodes" {
  type    = list(string)
  default = ["urano", "jupiter", "saturno"]
}

variable "talos_template" {
  type    = string
  default = "talos-template" # Cambia esto por el nombre real de tu plantilla Talos
}

variable "cluster_name" {
  type    = string
  default = "talos-cluster"
}

variable "control_plane_ips" {
  type    = list(string)
  default = ["192.168.1.201", "192.168.1.202", "192.168.1.203"]
}

variable "worker_ips" {
  type    = list(string)
  default = ["192.168.1.204", "192.168.1.205", "192.168.1.206"]
}

variable "gateway" {
  type    = string
  default = "192.168.1.1"
}

variable "dns_servers" {
  type    = list(string)
  default = ["1.1.1.1", "8.8.8.8"]
}
