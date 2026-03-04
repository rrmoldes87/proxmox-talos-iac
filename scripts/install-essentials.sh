#!/bin/bash
set -e

# Configurar KUBECONFIG
export KUBE_CONFIG=/home/raul/homelab/talos/kubeconfig

echo "--- 1. Añadiendo repositorios de Helm ---"
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm repo add traefik https://traefik.github.io/charts
helm repo update

echo "--- 2. Instalando Metrics Server ---"
helm upgrade --install metrics-server metrics-server/metrics-server \
  --kubeconfig "$KUBE_CONFIG" \
  --namespace kube-system \
  --set args={--kubelet-insecure-tls}

echo "--- 3. Instalando Local Path Provisioner ---"
kubectl --kubeconfig "$KUBE_CONFIG" apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.31/deploy/local-path-storage.yaml
kubectl --kubeconfig "$KUBE_CONFIG" patch storageclass local-path -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'

echo "--- 4. Instalando Traefik Ingress Proxy ---"
helm upgrade --install traefik traefik/traefik \
  --kubeconfig "$KUBE_CONFIG" \
  --namespace traefik \
  --create-namespace

echo "--- Verificando instalación ---"
sleep 5
kubectl --kubeconfig "$KUBE_CONFIG" get po -A
kubectl --kubeconfig "$KUBE_CONFIG" get sc
