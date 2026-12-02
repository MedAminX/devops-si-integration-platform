$ErrorActionPreference = "Stop"

if (-not (Test-Path ".env")) {
    throw "Fichier .env introuvable. Copiez .env.example vers .env et configurez vos identifiants."
}

$envMap = @{}
Get-Content ".env" | Where-Object { $_ -match "^[^#].*=" } | ForEach-Object {
    $parts = $_ -split "=", 2
    $envMap[$parts[0].Trim()] = $parts[1].Trim()
}

$container = $envMap["MONGO_CONTAINER_NAME"]
$user      = $envMap["MONGO_INITDB_ROOT_USERNAME"]
$pass      = $envMap["MONGO_INITDB_ROOT_PASSWORD"]
$dbName    = $envMap["MONGO_DB_NAME"]
$colName   = $envMap["MONGO_COLLECTION"]

$tempDir = Join-Path $env:TEMP "si_mongo_import"
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

try {
    Write-Host "=== Extraction de data/restaurants.zip ===" -ForegroundColor Cyan
    Expand-Archive -Path ".\data\restaurants.zip" -DestinationPath $tempDir -Force

    Write-Host "=== Copie vers le conteneur $container et import mongoimport ===" -ForegroundColor Cyan
    docker cp "$tempDir\restaurants.json" "${container}:/tmp/restaurants.json"

    docker exec -e MDB_USER="$user" -e MDB_PASS="$pass" -e MDB_DB="$dbName" -e MDB_COL="$colName" $container `
        bash -c 'mongoimport --username "$MDB_USER" --password "$MDB_PASS" --authenticationDatabase admin --db "$MDB_DB" --collection "$MDB_COL" --drop --file /tmp/restaurants.json && rm -f /tmp/restaurants.json'

    Write-Host "[OK] Importation terminee dans ${dbName}.${colName}." -ForegroundColor Green
}
finally {
    Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}