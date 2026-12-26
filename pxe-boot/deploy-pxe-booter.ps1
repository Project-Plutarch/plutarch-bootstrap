$envFile = Join-Path $PSScriptRoot '../../plutarch-config/bootstrap/pxe-boot/.env'
$composeFile = Join-Path $PSScriptRoot 'compose.yaml'
if (-not (Test-Path -LiteralPath $envFile)) { throw "PXE environment file not found: $envFile" }
docker compose --env-file $envFile --file $composeFile up
if ($LASTEXITCODE -ne 0) { throw "PXE boot service failed" }
