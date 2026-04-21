#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${PROJECT_DIR}/backups/$(date +%Y-%m-%d_%H-%M-%S)"

mkdir -p "${BACKUP_DIR}"

cp -R "${PROJECT_DIR}/bootstrap" "${BACKUP_DIR}/bootstrap"
cp -R "${PROJECT_DIR}/manifests" "${BACKUP_DIR}/manifests"
cp -R "${PROJECT_DIR}/docs" "${BACKUP_DIR}/docs"
cp "${PROJECT_DIR}/05_Kubernetes_K8s_Microservices_Server_План.md" "${BACKUP_DIR}/"
cp "${PROJECT_DIR}/README.md" "${BACKUP_DIR}/"

echo "Backup created: ${BACKUP_DIR}"
