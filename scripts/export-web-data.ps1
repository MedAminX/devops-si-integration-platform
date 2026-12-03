$ErrorActionPreference = "Stop"

if (-not (Test-Path ".env")) {
    throw "Fichier .env introuvable."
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

Write-Host "=== Exportation de la collection $colName depuis $container ===" -ForegroundColor Cyan

docker exec -e MDB_USER="$user" -e MDB_PASS="$pass" -e MDB_DB="$dbName" -e MDB_COL="$colName" $container `
    bash -c 'mongoexport --username "$MDB_USER" --password "$MDB_PASS" --authenticationDatabase admin --db "$MDB_DB" --collection "$MDB_COL" --fields=name,borough,cuisine,restaurant_id,address.building,address.street,address.zipcode --jsonArray --out /tmp/restaurants-data.json'

docker cp "${container}:/tmp/restaurants-data.json" ".\docker\nginx\site-1\html\restaurants-data.json"
Copy-Item ".\docker\nginx\site-1\html\restaurants-data.json" -Destination ".\docker\nginx\site-2\html\restaurants-data.json" -Force

docker exec $container rm -f /tmp/restaurants-data.json

Write-Host "[OK] Fichier restaurants-data.json genere pour site-1 et site-2." -ForegroundColor Green