#!/usr/bin/env pwsh

param(
    [string]$ServiceName = ""
)

Set-Location $PSScriptRoot/..

if (-not $ServiceName) {
    Write-Host "Input service name: .\scripts\console.ps1 <service_name>" -ForegroundColor Red
    Write-Host "Access services: frontend, backend, postgres, haproxy" -ForegroundColor Yellow
    exit 1
}

Write-Host "Connect to service: $ServiceName" -ForegroundColor Green

switch ($ServiceName) {
    "postgres" { docker compose exec postgres psql -U admin testdb }
    default { docker compose exec $ServiceName sh }
}