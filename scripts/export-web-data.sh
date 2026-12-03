#!/usr/bin/env bash
set -euo pipefail

if [ ! -f ".env" ]; then
  echo "Erreur: fichier .env introuvable." >&2
  exit 1
fi

set -a
source .env
set +a

docker exec -e MDB_USER="$MONGO_INITDB_ROOT_USERNAME" \
            -e MDB_PASS="$MONGO_INITDB_ROOT_PASSWORD" \
            -e MDB_DB="$MONGO_DB_NAME" \
            -e MDB_COL="$MONGO_COLLECTION" \
            "$MONGO_CONTAINER_NAME" \
            bash -c 'mongoexport --username "$MDB_USER" --password "$MDB_PASS" --authenticationDatabase admin --db "$MDB_DB" --collection "$MDB_COL" --fields=name,borough,cuisine,restaurant_id,address.building,address.street,address.zipcode --jsonArray --out /tmp/restaurants-data.json'

docker cp "${MONGO_CONTAINER_NAME}:/tmp/restaurants-data.json" "./docker/nginx/site-1/html/restaurants-data.json"
cp "./docker/nginx/site-1/html/restaurants-data.json" "./docker/nginx/site-2/html/restaurants-data.json"
docker exec "$MONGO_CONTAINER_NAME" rm -f /tmp/restaurants-data.json

echo "[OK] Fichier restaurants-data.json généré pour site-1 et site-2."