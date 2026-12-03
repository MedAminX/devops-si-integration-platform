#!/usr/bin/env bash
set -euo pipefail
source .env

echo "=== Tests d'intégration — Mini-projet Intégration SI ==="
docker network inspect bis_network --format "Réseau: {{.Name}} -> {{range .Containers}}{{.Name}} ({{.IPv4Address}}) {{end}}"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

DOC_COUNT=$(echo 'print(db.restaurants.countDocuments());' | docker exec -i -e MDB_USER="$MONGO_INITDB_ROOT_USERNAME" -e MDB_PASS="$MONGO_INITDB_ROOT_PASSWORD" si_mongodb bash -c 'mongosh --quiet -u "$MDB_USER" -p "$MDB_PASS" --authenticationDatabase admin si_restaurants' | tail -n1)
echo "Documents dans restaurants : ${DOC_COUNT}"

for port in 8081 8082 8083; do
  code=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:${port}")
  echo "HTTP localhost:${port} -> ${code}"
done

jk_code=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:8080/login")
echo "HTTP Jenkins localhost:8080/login -> ${jk_code}"