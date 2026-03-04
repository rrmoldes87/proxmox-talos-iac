#!/bin/bash
set -e

# Configure KUBECONFIG
export KUBE_CONFIG=/home/raul/homelab/talos/kubeconfig

echo "--- 1. Adding Helm repositories ---"
helm repo add metallb https://metallb.github.io/metallb
helm repo add jetstack https://charts.jetstack.io
helm repo add argo https://argoproj.github.io/argo-helm
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

echo "--- 2. Installing MetalLB (Load Balancer) ---"
helm upgrade --install metallb metallb/metallb \
  --kubeconfig "$KUBE_CONFIG" \
  --namespace metallb-system \
  --create-namespace

echo "--- 3. Configuring IP range for MetalLB (192.168.1.240-250) ---"
# Wait for MetalLB CRDs to be ready
echo "Waiting for MetalLB..."
sleep 30 
cat <<EOF | kubectl --kubeconfig "$KUBE_CONFIG" apply -f -
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: first-pool
  namespace: metallb-system
spec:
  addresses:
  - 192.168.1.240-192.168.1.250
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: l2-adv
  namespace: metallb-system
EOF

echo "--- 4. Installing cert-manager (TLS) ---"
helm upgrade --install cert-manager jetstack/cert-manager \
  --kubeconfig "$KUBE_CONFIG" \
  --namespace cert-manager \
  --create-namespace \
  --set crds.enabled=true

echo "--- 5. Installing ArgoCD (GitOps) ---"
helm upgrade --install argocd argo/argo-cd \
  --kubeconfig "$KUBE_CONFIG" \
  --namespace argocd \
  --create-namespace

echo "--- 6. Installing kube-prometheus-stack (Monitoring) ---"
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
  --kubeconfig "$KUBE_CONFIG" \
  --namespace monitoring \
  --create-namespace \
  --set kubeControllerManager.enabled=false \
  --set kubeScheduler.enabled=false \
  --set kubeProxy.enabled=false \
  --set grafana.adminPassword=admin

echo "--- Verifying pods ---"
kubectl --kubeconfig "$KUBE_CONFIG" get pods -A
