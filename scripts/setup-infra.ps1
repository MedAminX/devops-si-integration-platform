$ErrorActionPreference = "Stop"

$NetworkName = "bis_network"
$Volumes = @("si_mongodb_data", "si_jenkins_home", "si_jenkins_config")

Write-Host "=== Verification / Creation du reseau Docker : $NetworkName ===" -ForegroundColor Cyan
$existingNet = docker network ls --filter "name=^${NetworkName}$" --format "{{.Name}}"
if (-not $existingNet) {
    docker network create --driver bridge $NetworkName | Out-Null
    Write-Host "[OK] Reseau '$NetworkName' cree." -ForegroundColor Green
} else {
    Write-Host "[INFO] Reseau '$NetworkName' existe deja." -ForegroundColor Yellow
}

Write-Host "=== Verification / Creation des volumes persistants ===" -ForegroundColor Cyan
foreach ($vol in $Volumes) {
    $existingVol = docker volume ls --filter "name=^${vol}$" --format "{{.Name}}"
    if (-not $existingVol) {
        docker volume create $vol | Out-Null
        Write-Host "[OK] Volume '$vol' cree." -ForegroundColor Green
    } else {
        Write-Host "[INFO] Volume '$vol' existe deja." -ForegroundColor Yellow
    }
}