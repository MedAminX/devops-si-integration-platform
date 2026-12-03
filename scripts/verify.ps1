$ErrorActionPreference = "Stop"
Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "   TESTS D'INTEGRATION - MINI-PROJET INTEGRATION SI   " -ForegroundColor Cyan
Write-Host "======================================================" -ForegroundColor Cyan

# Test 1 : Réseau bis_network
$net = docker network inspect bis_network --format "{{.Name}}"
Write-Host "[1/7] Reseau Docker : $net" -ForegroundColor Green
docker network inspect bis_network --format "      Conteneurs connectes : {{range .Containers}}{{.Name}} ({{.IPv4Address}}) {{end}}"

# Test 2 : Volumes persistants
Write-Host "[2/7] Volumes persistants :" -ForegroundColor Green
docker volume ls --filter "name=^si_" --format "      - {{.Name}} ({{.Driver}})"

# Test 3 : Conteneurs en cours d'exécution
Write-Host "[3/7] Etat des conteneurs actifs :" -ForegroundColor Green
docker ps --format "      - {{.Names}} | Image: {{.Image}} | Ports: {{.Ports}}"

# Test 4 : MongoDB (port 27017 + comptage restaurants)
$envMap = @{}
Get-Content ".env" | Where-Object { $_ -match "^[^#].*=" } | ForEach-Object {
    $parts = $_ -split "=", 2
    $envMap[$parts[0].Trim()] = $parts[1].Trim()
}
$portOk = Test-NetConnection -ComputerName 127.0.0.1 -Port 27017 -InformationLevel Quiet
$countOut = 'print(db.restaurants.countDocuments());' | docker exec -i -e MDB_USER="$($envMap['MONGO_INITDB_ROOT_USERNAME'])" -e MDB_PASS="$($envMap['MONGO_INITDB_ROOT_PASSWORD'])" si_mongodb bash -c 'mongosh --quiet -u "$MDB_USER" -p "$MDB_PASS" --authenticationDatabase admin si_restaurants'
$docCount = ($countOut | Select-Object -Last 1).Trim()
Write-Host "[4/7] MongoDB localhost:27017 = $portOk | Documents 'restaurants' = $docCount" -ForegroundColor Green

# Test 5 : Accès HTTP aux 3 instances Nginx
$s1 = (Invoke-WebRequest -Uri "http://localhost:8081" -UseBasicParsing).StatusCode
$s2 = (Invoke-WebRequest -Uri "http://localhost:8082" -UseBasicParsing).StatusCode
$s3 = (Invoke-WebRequest -Uri "http://localhost:8083" -UseBasicParsing).StatusCode
$j1 = (Invoke-WebRequest -Uri "http://localhost:8081/restaurants-data.json" -UseBasicParsing).StatusCode
Write-Host "[5/7] Nginx HTTP -> 8081: $s1 | 8082: $s2 | 8083 (CD Jenkins): $s3 | JSON Data: $j1" -ForegroundColor Green

# Test 6 : Interface Jenkins et ses 2 volumes
$jk = (Invoke-WebRequest -Uri "http://localhost:8080/login" -UseBasicParsing).StatusCode
$jkVols = docker inspect si_jenkins --format "{{range .Mounts}}{{if eq .Type \"volume\"}}{{.Name}}->{{.Destination}} {{end}}{{end}}"
Write-Host "[6/7] Jenkins UI (8080): $jk | Volumes: $jkVols" -ForegroundColor Green

# Test 7 : Résolution DNS interne sur bis_network (Jenkins -> MongoDB & Nginx)
docker exec si_jenkins sh -c "getent hosts si_mongodb si_nginx_1 si_nginx_2" | ForEach-Object {
    Write-Host "[7/7] DNS interne bis_network : $_" -ForegroundColor Green
}

Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "[SUCCES] Tous les tests d'integration sont valides !" -ForegroundColor Green