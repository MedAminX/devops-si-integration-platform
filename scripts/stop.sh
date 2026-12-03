#!/usr/bin/env bash
set -euo pipefail
echo "=== Arrêt propre des conteneurs (conservation des volumes) ==="
docker compose stop
CD_IDS=$(docker ps -q --filter "name=^si_nginx_cd_")
if [ -n "$CD_IDS" ]; then
  echo "$CD_IDS" | xargs -r docker stop >/dev/null
  echo "[OK] Conteneur(s) Nginx CD arrêté(s)."
fi
docker ps