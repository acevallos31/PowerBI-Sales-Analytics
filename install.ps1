$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Docker-Run {
    & docker @args
    if ($LASTEXITCODE -ne 0) { throw "Docker command failed: exit $LASTEXITCODE" }
}
Docker-Run info
Docker-Run compose version
if (-not (Test-Path .env)) {
    $bytes = New-Object byte[] 24
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    $secret = 'Aa1!' + ([BitConverter]::ToString($bytes).Replace('-', '').ToLower())
    $config = (Get-Content .env.example -Raw) -replace '(?m)^MSSQL_SA_PASSWORD=\r?$', "MSSQL_SA_PASSWORD=$secret"
    [IO.File]::WriteAllText((Join-Path $PWD '.env'), $config, (New-Object Text.UTF8Encoding($false)))
}
Docker-Run compose -f docker-compose.yml -f compose.scheduler.yml --profile scheduler stop scheduler
Docker-Run compose -f docker-compose.yml -f compose.install.yml up -d --wait --wait-timeout 600 sqlserver
Docker-Run compose -f docker-compose.yml -f compose.install.yml run --build --rm installer
Docker-Run compose -f docker-compose.yml -f compose.install.yml -f compose.scheduler.yml --profile scheduler up -d --build scheduler
Write-Host 'Installation finished. CSV files: exports/. Power BI server: localhost,1433 (or configured SQL_PORT).'
