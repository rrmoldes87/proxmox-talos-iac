#!/bin/bash
# 🚀 Talos Linux Proxmox Template Creator
# This script automates the creation of a reusable Talos Linux template in Proxmox.
# ⚠️ RUN THIS DIRECTLY ON YOUR PROXMOX HOST (SSH).

set -euo pipefail # Exit on error, undefined vars, or pipe failures

# --- Configuration (Adjust as needed) ---
VM_ID=${1:-8001}                # VM ID for the template (default 8001)
VM_NAME="talos-template"        # Display name in Proxmox
STORAGE="local-lvm"             # Target storage for the disk
IMAGE_NAME="talos-nocloud.raw"  # Ensure this file is present in the current dir
BRIDGE="vmbr0"                  # Network bridge to use

echo "==> 🏗️  Checking image file: $IMAGE_NAME..."
if [ ! -f "$IMAGE_NAME" ]; then
    echo "❌ Error: $IMAGE_NAME not found. Please upload it to your Proxmox host first."
    exit 1
fi

echo "==> 🧹 Cleaning up existing VM with ID $VM_ID (if any)..."
qm destroy "$VM_ID" --purge 2>/dev/null || true

echo "==> 🏗️  1. Creating base VM skeleton..."
qm create "$VM_ID" --name "$VM_NAME" \
    --memory 2048 \
    --cores 2 \
    --net0 virtio,bridge="$BRIDGE"

echo "==> 💾 2. Importing Talos OS image to storage: $STORAGE..."
qm importdisk "$VM_ID" "$IMAGE_NAME" "$STORAGE"

echo "==> 📎 3. Attaching imported disk and configuring SCSI..."
# CRITICAL: Talos requires 'virtio-scsi-pci' for reliable disk recognition
qm set "$VM_ID" --scsihw virtio-scsi-pci --scsi0 "$STORAGE:vm-$VM_ID-disk-0"

echo "==> ⚙️  4. Configuring boot order and display..."
qm set "$VM_ID" --boot c --bootdisk scsi0
qm set "$VM_ID" --serial0 socket --vga serial0

echo "==> ☁️  5. Adding Cloud-Init device (for Terraform compatibility)..."
qm set "$VM_ID" --ide2 "$STORAGE:cloudinit"

echo "==> 💎 6. Converting VM to official Proxmox Template..."
qm template "$VM_ID"

echo "✅ DONE! Your Talos template '$VM_NAME' (ID: $VM_ID) is ready to be used by Terraform."
