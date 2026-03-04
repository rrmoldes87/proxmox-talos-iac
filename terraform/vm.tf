resource "proxmox_vm_qemu" "talos_control_plane" {
  count       = 3
  name        = "talos-cp-${count.index + 1}"
  target_node = element(var.proxmox_nodes, count.index)
  clone       = var.talos_template
  full_clone  = true
  onboot      = true
  scsihw      = "virtio-scsi-pci"
  boot        = "order=scsi0;ide2"
  
  cpu {
    cores   = 4
    sockets = 1
  }
  
  memory  = 6144
  agent   = 1
  balloon = 0
  
  network {
    id     = "0"
    model  = "virtio"
    bridge = "vmbr0"
  }

  disks {
    ide {
      ide2 {
        cloudinit {
          storage = "local-lvm"
        }
      }
    }
    scsi {
      scsi0 {
        disk {
          size    = 32
          storage = "local-lvm"
        }
      }
    }
  }

  os_type   = "cloud-init"
  ipconfig0 = "ip=${var.control_plane_ips[count.index]}/24,gw=${var.gateway}"
}

resource "proxmox_vm_qemu" "talos_worker" {
  count       = 3
  name        = "talos-worker-${count.index + 1}"
  target_node = element(var.proxmox_nodes, count.index)
  clone       = var.talos_template
  full_clone  = true
  onboot      = true
  scsihw      = "virtio-scsi-pci"
  boot        = "order=scsi0;ide2"
  
  cpu {
    cores   = 4
    sockets = 1
  }
  
  memory  = 6144
  agent   = 1
  balloon = 0
  
  network {
    id     = "0"
    model  = "virtio"
    bridge = "vmbr0"
  }

  disks {
    ide {
      ide2 {
        cloudinit {
          storage = "local-lvm"
        }
      }
    }
    scsi {
      scsi0 {
        disk {
          size    = 32
          storage = "local-lvm"
        }
      }
    }
  }

  os_type   = "cloud-init"
  ipconfig0 = "ip=${var.worker_ips[count.index]}/24,gw=${var.gateway}"
}

output "talos_config" {
  value     = data.talos_client_configuration.this.talos_config
  sensitive = true
}

output "cp_config" {
  value     = data.talos_machine_configuration.cp.machine_configuration
  sensitive = true
}

output "worker_config" {
  value     = data.talos_machine_configuration.worker.machine_configuration
  sensitive = true
}
