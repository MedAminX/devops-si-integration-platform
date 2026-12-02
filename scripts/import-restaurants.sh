#!/usr/bin/env bash
set -euo pipefail

if [ ! -f ".env" ]; then
  echo "Erreur: fichier .env introuvable." >&2
  exit 1
fi

set -a
source .env
set +a

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

unzip -q -o ./data/restaurants.zip -d "$TMP_DIR"
docker cp "$TMP_DIR/restaurants.json" "${MONGO_CONTAINER_NAME}:/tmp/restaurants.json"

docker exec -e MDB_USER="$MONGO_INITDB_ROOT_USERNAME" \
            -e MDB_PASS="$MONGO_INITDB_ROOT_PASSWORD" \
            -e MDB_DB="$MONGO_DB_NAME" \
            -e MDB_COL="$MONGO_COLLECTION" \
            "$MONGO_CONTAINER_NAME" \
            bash -c 'mongoimport --username "$MDB_USER" --password "$MDB_PASS" --authenticationDatabase admin --db "$MDB_DB" --collection "$MDB_COL" --drop --file /tmp/restaurants.json && rm -f /tmp/restaurants.json'

echo "[OK] Importation terminée dans ${MONGO_DB_NAME}.${MONGO_COLLECTION}."