param([Parameter(Mandatory = $true)][string]$Image)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'BLOCKED: Docker is unavailable. No database was contacted.'
}
if ($Image -notmatch '^postgis/postgis@sha256:[0-9a-f]{64}$') {
    throw 'Supply a reviewed postgis/postgis image pinned by a real SHA-256 digest.'
}
if ($env:DOCKER_HOST -and $env:DOCKER_HOST -notmatch '^(npipe://|unix://)') {
    throw 'Remote Docker endpoints are forbidden for this validation.'
}
$context = docker context inspect --format '{{.Endpoints.docker.Host}}'
if ($LASTEXITCODE -ne 0 -or $context -notmatch '^(npipe://|unix://)') {
    throw 'A local Docker context is required.'
}
docker image inspect $Image *> $null
if ($LASTEXITCODE -ne 0) { throw 'Image not available locally. Review and pull it separately.' }
$container = 'cortexx-schema-' + [guid]::NewGuid().ToString('N')
$created = $false
try {
    # Trust auth is confined to this networkless disposable container, with no published ports.
    Write-Output "Validation container: $container"
    Write-Output "Pinned image: $Image"
    docker run --detach --name $container --label cortexx.purpose=schema-validation --network none --memory 512m --cpus 1 --pids-limit 128 --env POSTGRES_HOST_AUTH_METHOD=trust --env POSTGRES_DB=cortexx_validation $Image | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Container creation failed.' }
    $created = $true
    $ready = $false
    for ($attempt = 0; $attempt -lt 30; $attempt++) {
        $pidOne = docker exec $container cat /proc/1/comm
        docker exec $container pg_isready -U postgres -d cortexx_validation *> $null
        if ($LASTEXITCODE -eq 0 -and $pidOne -eq 'postgres') { $ready = $true; break }
        Start-Sleep -Seconds 1
    }
    if (-not $ready) { throw 'Disposable database did not become ready.' }
    docker inspect --format 'Isolation: network={{.HostConfig.NetworkMode}} ports={{json .HostConfig.PortBindings}} mounts={{json .Mounts}}' $container
    if ($LASTEXITCODE -ne 0) { throw 'Isolation inspection failed.' }
    # postgis images initialize extensions in public; remove only inside this new empty container.
    docker exec $container psql -X -v ON_ERROR_STOP=1 -U postgres -d cortexx_validation -c 'DROP EXTENSION IF EXISTS postgis_tiger_geocoder CASCADE; DROP EXTENSION IF EXISTS postgis_topology CASCADE; DROP EXTENSION IF EXISTS postgis CASCADE;'
    if ($LASTEXITCODE -ne 0) { throw 'Disposable extension preparation failed.' }
    $migrations = @(Get-ChildItem -LiteralPath (Join-Path $root 'supabase/migrations') -Filter '*.sql')
    if ($migrations.Count -ne 1) { throw 'Expected exactly one foundation migration; review validator before extending.' }
    Get-Content -Raw -LiteralPath $migrations[0].FullName | docker exec -i $container psql -X -v ON_ERROR_STOP=1 -U postgres -d cortexx_validation
    if ($LASTEXITCODE -ne 0) { throw 'Migration execution failed.' }
    docker exec $container psql -X -v ON_ERROR_STOP=1 -U postgres -d cortexx_validation -c 'SELECT version(); SELECT extensions.postgis_full_version();'
    if ($LASTEXITCODE -ne 0) { throw 'Database version inspection failed.' }
    Get-Content -Raw -LiteralPath (Join-Path $root 'tests/database.sql') | docker exec -i $container psql -X -v ON_ERROR_STOP=1 -U postgres -d cortexx_validation
    if ($LASTEXITCODE -ne 0) { throw 'Schema validation failed.' }
    Write-Output 'PASS: disposable migration and database checks; no hosted database contacted.'
} finally {
    if ($created) {
        $label = docker inspect --format '{{index .Config.Labels "cortexx.purpose"}}' $container
        if ($LASTEXITCODE -eq 0 -and $label -eq 'schema-validation') {
            docker rm --force --volumes $container | Out-Null
            if ($LASTEXITCODE -ne 0) { throw 'Disposable container cleanup failed.' }
            Write-Output "CLEANUP PASS: removed $container and its anonymous volume."
        } else {
            throw 'Container label check failed; cleanup stopped for manual review.'
        }
    }
}
