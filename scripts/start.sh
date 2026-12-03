#!/usr/bin/env bash
set -euo pipefail
echo "=== Démarrage de l'infrastructure et des services Intégration SI ==="
bash ./scripts/setup-infra.sh
docker compose up -d
docker compose ps