resource "talos_machine_secrets" "this" {
  talos_version = "v1.9.4"
}

data "talos_client_configuration" "this" {
  cluster_name         = var.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  nodes                = var.control_plane_ips
}

# Generar configuración para Control Plane
data "talos_machine_configuration" "cp" {
  cluster_name     = var.cluster_name
  cluster_endpoint = "https://${var.control_plane_ips[0]}:6443"
  machine_type     = "controlplane"
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = "v1.9.4"
}

# Generar configuración para Workers
data "talos_machine_configuration" "worker" {
  cluster_name     = var.cluster_name
  cluster_endpoint = "https://${var.control_plane_ips[0]}:6443"
  machine_type     = "worker"
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = "v1.9.4"
}

# Generar archivos locales
resource "local_file" "talosconfig" {
  content  = data.talos_client_configuration.this.talos_config
  filename = "${path.module}/config/talosconfig"
}

# Aplicar configuración a los Control Planes
resource "talos_machine_configuration_apply" "cp" {
  depends_on                  = [proxmox_vm_qemu.talos_control_plane]
  count                       = length(var.control_plane_ips)
  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.cp.machine_configuration
  node                        = var.control_plane_ips[count.index]
  
  config_patches = [
    yamlencode({
      machine = {
        network = {
          hostname = "talos-cp-${count.index + 1}"
          interfaces = [
            {
              interface = "eth0"
              addresses = ["${var.control_plane_ips[count.index]}/24"]
              mtu       = 1400
              routes = [
                {
                  network = "0.0.0.0/0"
                  gateway = var.gateway
                }
              ]
            }
          ]
        }
        install = {
          extensions = [
            {
              image = "ghcr.io/siderolabs/qemu-guest-agent:0.1.0"
            }
          ]
        }
      }
    })
  ]
}

# Aplicar configuración a los Workers
resource "talos_machine_configuration_apply" "worker" {
  depends_on                  = [proxmox_vm_qemu.talos_worker]
  count                       = length(var.worker_ips)
  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.worker.machine_configuration
  node                        = var.worker_ips[count.index]
  
  config_patches = [
    yamlencode({
      machine = {
        network = {
          hostname = "talos-worker-${count.index + 1}"
          interfaces = [
            {
              interface = "eth0"
              addresses = ["${var.worker_ips[count.index]}/24"]
              mtu       = 1400
              routes = [
                {
                  network = "0.0.0.0/0"
                  gateway = var.gateway
                }
              ]
            }
          ]
        }
        install = {
          extensions = [
            {
              image = "ghcr.io/siderolabs/qemu-guest-agent:0.1.0"
            }
          ]
        }
      }
    })
  ]
}

# Bootstrap del cluster
resource "talos_machine_bootstrap" "this" {
  depends_on           = [talos_machine_configuration_apply.cp]
  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = var.control_plane_ips[0]
}
