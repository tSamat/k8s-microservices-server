#!/usr/bin/env bash
set -euo pipefail

# Bootstrap script for Ubuntu node preparation before kubeadm init.
# Run as root on hyper-v2 after reviewing package versions and network settings.

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run this script as root."
  exit 1
fi

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOTSTRAP_DIR="${PROJECT_DIR}/bootstrap"

echo "[1/8] Loading kernel modules"
cat >/etc/modules-load.d/k8s.conf <<'EOF'
overlay
br_netfilter
EOF
modprobe overlay
modprobe br_netfilter

echo "[2/8] Applying sysctl settings"
install -m 0644 "${BOOTSTRAP_DIR}/sysctl-k8s.conf" /etc/sysctl.d/99-kubernetes.conf
sysctl --system

echo "[3/8] Disabling swap"
swapoff -a
sed -i.bak '/\sswap\s/s/^/#/' /etc/fstab

echo "[4/8] Installing base packages"
apt-get update
apt-get install -y apt-transport-https ca-certificates curl gpg

echo "[5/8] Installing containerd"
apt-get install -y containerd
mkdir -p /etc/containerd
install -m 0644 "${BOOTSTRAP_DIR}/containerd-config.toml" /etc/containerd/config.toml
systemctl restart containerd
systemctl enable containerd

echo "[6/8] Installing Kubernetes packages"
mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.30/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
cat >/etc/apt/sources.list.d/kubernetes.list <<'EOF'
deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.30/deb/ /
EOF
apt-get update
apt-get install -y kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl

echo "[7/8] Enabling kubelet"
systemctl enable kubelet
systemctl restart kubelet || true

echo "[8/8] Bootstrap completed"
echo "Next step: kubeadm init --config ${BOOTSTRAP_DIR}/kubeadm-config.yaml"
