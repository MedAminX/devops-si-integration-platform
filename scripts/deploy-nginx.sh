#!/usr/bin/env bash
set -euo pipefail

BUILD_TAG="${1:-1}"
IMAGE_NAME="integration-si-nginx-cd:${BUILD_TAG}"
CONTAINER_NAME="si_nginx_cd_${BUILD_TAG}"
NETWORK_NAME="bis_network"
HOST_HTTP_PORT="8083"
HOST_HTTPS_PORT="8443"

echo "=== [1/4] Suppression d'un éventuel ancien conteneur CD sur les ports ${HOST_HTTP_PORT}/${HOST_HTTPS_PORT} ==="
OLD_CONTAINERS=$(docker ps -a --filter "name=^si_nginx_cd_" --format "{{.Names}}")
if [ -n "$OLD_CONTAINERS" ]; then
  echo "$OLD_CONTAINERS" | xargs -r docker rm -f
fi

echo "=== [2/4] Construction de la nouvelle image Nginx : ${IMAGE_NAME} ==="
docker build -f docker/nginx/Dockerfile.release -t "${IMAGE_NAME}" .

echo "=== [3/4] Création et démarrage du NOUVEAU conteneur Nginx : ${CONTAINER_NAME} ==="
docker run -d \
  --name "${CONTAINER_NAME}" \
  --network "${NETWORK_NAME}" \
  -p "${HOST_HTTP_PORT}:80" \
  -p "${HOST_HTTPS_PORT}:443" \
  --restart unless-stopped \
  "${IMAGE_NAME}"

echo "=== [4/4] Vérification du réseau bis_network et de la réponse HTTP ==="
sleep 2
docker ps --filter "name=^${CONTAINER_NAME}$"
docker network inspect "${NETWORK_NAME}" --format "{{.Name}} -> {{range .Containers}}{{.Name}} ({{.IPv4Address}}) {{end}}"

HTTP_CODE=$(docker exec "${CONTAINER_NAME}" wget -q -S -O /dev/null http://127.0.0.1:80 2>&1 | awk '/HTTP\// {print $2}' | tail -n1)
echo "Statut HTTP interne de ${CONTAINER_NAME} : ${HTTP_CODE}"
if [ "${HTTP_CODE}" != "200" ]; then
  echo "Erreur: le nouveau conteneur Nginx n'a pas répondu avec HTTP 200." >&2
  exit 1
fi