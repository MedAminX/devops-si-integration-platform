#!/usr/bin/env bash
set -euo pipefail

NETWORK_NAME="bis_network"
VOLUMES=("si_mongodb_data" "si_jenkins_home" "si_jenkins_config")

if ! docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  docker network create --driver bridge "$NETWORK_NAME"
  echo "[OK] Réseau '$NETWORK_NAME' créé."
else
  echo "[INFO] Réseau '$NETWORK_NAME' existe déjà."
fi

for vol in "${VOLUMES[@]}"; do
  if ! docker volume inspect "$vol" >/dev/null 2>&1; then
    docker volume create "$vol"
    echo "[OK] Volume '$vol' créé."
  else
    echo "[INFO] Volume '$vol' existe déjà."
  fi
done