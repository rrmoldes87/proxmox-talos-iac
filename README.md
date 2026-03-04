# 🚀 Proxmox + Talos Linux + Kubernetes: Zero to Production Homelab

Welcome to the definitive guide for deploying a production-grade Kubernetes cluster in a Homelab environment using **Proxmox VE**, **Talos Linux**, and **GitOps (ArgoCD)**.

This guide is designed to work **"first time right"**, addressing common pitfalls such as Proxmox Corosync network drops, Talos disk recognition issues, and ArgoCD/Traefik SSL conflicts.

---

## 📁 Project Structure

The repository is organized as follows:
- `terraform/`: Infrastructure as Code (Proxmox VMs, Talos secrets).
- `configs/`: Talos machine configurations (`cp.yaml`, `worker.yaml`) and `talosconfig`.
- `manifests/`: Kubernetes YAMLs for core services (ArgoCD, Traefik, Ingresses).
- `scripts/`: Automation scripts for template creation and stack installation.
- `kubeconfig`: Main entry point for `kubectl` (in root for convenience).

---

## 🛠️ Phase 0: Prerequisites (Before Terraform)

Before launching Terraform, you must have your Proxmox cluster ready and a Talos Linux template prepared.

### 0.1 Proxmox VE Cluster
- Install Proxmox VE on your physical nodes.
- **Link:** [Proxmox VE Installation Guide](https://pve.proxmox.com/wiki/Installation)
- Ensure you have a working bridge (usually `vmbr0`) and an API Token for Terraform.

### 0.2 Generate Talos Linux Image
Talos Linux uses a "Factory" to generate customized images.
1.  Go to [Talos Image Factory](https://factory.talos.dev/).
2.  Select your architecture (usually `amd64`) and version.
3.  Add any required system extensions (e.g., `qemu-guest-agent`).
4.  Download the **ISO** or **Disk Image** (raw.xz).

### 0.3 Create the Proxmox Template
We provide an automated script in `scripts/create-template.sh`.
1.  Upload the Talos `.raw` image to your Proxmox host.
2.  Run the script:
    ```bash
    chmod +x scripts/create-template.sh
    ./scripts/create-template.sh
    ```

---

## 🏗️ Architecture Overview

- **Hypervisor:** Proxmox VE (3-Node Cluster)
- **OS:** Talos Linux (Immutable, API-driven, Secure)
- **Kubernetes Nodes:** 6 Total (3x Control Plane, 3x Workers)
- **CNI:** Flannel
- **Storage:** Rancher Local Path Provisioner
- **Load Balancer:** MetalLB (L2 mode)
- **Ingress:** Traefik
- **GitOps:** ArgoCD
- **Monitoring:** kube-prometheus-stack

---

## ⚠️ Critical Fixes Applied

1.  **SCSI Controller:** Explicitly set to `virtio-scsi-pci` for Talos disk recognition.
2.  **MTU Bug:** Nodes' `eth0` MTU set to **1400** to prevent Proxmox Corosync network drops.
3.  **Pod Security:** MetalLB namespace labeled as `privileged` to allow speaker deployment.

---

## 🛠️ Step 1: Infrastructure Provisioning (Terraform)

1.  **Navigate to directory:**
    ```bash
    cd terraform/
    ```
2.  **Initialize and Apply:**
    ```bash
    terraform init
    terraform apply
    ```

---

## 🧠 Step 2: Talos OS Configuration & Bootstrapping

### 2.1 Extract Configurations
Extract the generated YAMLs from Terraform state (run from root):
```bash
terraform -chdir=terraform output -raw cp_config > configs/cp.yaml
terraform -chdir=terraform output -raw worker_config > configs/worker.yaml
terraform -chdir=terraform output -raw talos_config > configs/talosconfig
export TALOSCONFIG=$(pwd)/configs/talosconfig
```

### 2.2 Apply MTU Patch & Config
```bash
# Apply to Control Planes (Example)
talosctl apply-config -n 192.168.1.201 --file configs/cp.yaml --insecure

# Bootstrap (Only on the FIRST control plane)
talosctl bootstrap -n 192.168.1.201 -e 192.168.1.201
```

### 2.3 Retrieve Kubeconfig
```bash
talosctl kubeconfig -n 192.168.1.201 -e 192.168.1.201 .
export KUBECONFIG=$(pwd)/kubeconfig
```

---

## 📖 Cheat Sheet: Useful Commands

### 🛠️ Talos Management (`talosctl`)
Always ensure `TALOSCONFIG` is set: `export TALOSCONFIG=$(pwd)/configs/talosconfig`

| Command | Description |
| :--- | :--- |
| `talosctl dashboard -n <IP>` | Real-time dashboard of a node (CPU, RAM, Logs). |
| `talosctl health -n <IP> -e <IP>` | Check cluster health and etcd status. |
| `talosctl containers -n <IP>` | List all containers running on a node (including system). |
| `talosctl services -n <IP>` | List status of all system services. |
| `talosctl logs -n <IP> <service>` | View logs for a specific Talos service. |
| `talosctl get members` | View etcd cluster membership. |
| `talosctl reboot -n <IP>` | Safely reboot a node. |

### ☸️ Kubernetes Management (`kubectl`)
Always ensure `KUBECONFIG` is set: `export KUBECONFIG=$(pwd)/kubeconfig`

| Command | Description |
| :--- | :--- |
| `kubectl get nodes -o wide` | List all nodes and their status/IPs/OS. |
| `kubectl get pods -A` | See all pods running in the cluster. |
| `kubectl top nodes` | See real-time CPU/RAM usage per node. |
| `kubectl get svc -A` | List all services and their LoadBalancer IPs. |
| `k9s` | Terminal UI for managing everything (Highly Recommended). |

---

## 🎉 Conclusion
Your cluster is now organized, stable, and easy to manage. Use the Cheat Sheet above for daily operations!
