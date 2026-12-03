$ErrorActionPreference = "Stop"
Write-Host "=== Demarrage de l'infrastructure et des services Integration SI ===" -ForegroundColor Cyan
powershell -ExecutionPolicy Bypass -File .\scripts\setup-infra.ps1
docker compose up -d
docker compose ps