#!/usr/bin/env bash
set -euo pipefail

echo "== systemd services =="
systemctl is-active containerd
systemctl is-active kubelet

echo "== cluster info =="
kubectl cluster-info

echo "== nodes =="
kubectl get nodes -o wide

echo "== system pods =="
kubectl get pods -n kube-system

echo "== all namespaces =="
kubectl get ns

echo "== ingress =="
kubectl get ingress -A
