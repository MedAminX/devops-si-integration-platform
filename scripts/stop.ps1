$ErrorActionPreference = "Stop"
Write-Host "=== Arret propre des conteneurs (conservation des volumes) ===" -ForegroundColor Cyan
docker compose stop
$cdContainers = docker ps -q --filter "name=^si_nginx_cd_"
if ($cdContainers) {
    $cdContainers | ForEach-Object { docker stop $_ | Out-Null }
    Write-Host "[OK] Conteneur(s) Nginx CD arrete(s)." -ForegroundColor Green
}
docker ps