#!/usr/bin/env pwsh

param(
    [string]$BackupName = "backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
)

Set-Location $PSScriptRoot/..

$BackupDir = "scripts/backup/$BackupName"
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

Write-Host "Creating reserve copy: $BackupName" -ForegroundColor Green

Write-Host "Reserve data base copy..." -ForegroundColor Yellow
docker compose exec -T postgres pg_dump -U admin testdb > "$BackupDir/database_backup.sql"

Write-Host "Reserve cfg copy..." -ForegroundColor Yellow

$BackendBackupDir = "$BackupDir/backend_config"
New-Item -ItemType Directory -Force -Path $BackendBackupDir | Out-Null
if (Test-Path ".\backend\config") {
    Copy-Item -Path ".\backend\config\*" -Destination $BackendBackupDir -Recurse -Force
}

$FrontendBackupDir = "$BackupDir/frontend"
New-Item -ItemType Directory -Force -Path $FrontendBackupDir | Out-Null
if (Test-Path ".\frontend") {
    Copy-Item -Path ".\frontend\package.json" -Destination $FrontendBackupDir -Force -ErrorAction SilentlyContinue
    Copy-Item -Path ".\frontend\src\*" -Destination "$FrontendBackupDir\src" -Recurse -Force -ErrorAction SilentlyContinue
    Copy-Item -Path ".\frontend\public\*" -Destination "$FrontendBackupDir\public" -Recurse -Force -ErrorAction SilentlyContinue
    Copy-Item -Path ".\frontend\astro.config.mjs" -Destination $FrontendBackupDir -Force -ErrorAction SilentlyContinue
}

$DevConfigBackupDir = "$BackupDir/dev-config"
New-Item -ItemType Directory -Force -Path $DevConfigBackupDir | Out-Null
Copy-Item -Path ".\docker-compose.yml" -Destination $DevConfigBackupDir -Force
Copy-Item -Path "\.env" -Destination $DevConfigBackupDir -Force -ErrorAction SilentlyContinue
Copy-Item -Path ".\Dockerfile.backend" -Destination $DevConfigBackupDir -Force -ErrorAction SilentlyContinue
Copy-Item -Path ".\Dockerfile.frontend" -Destination $DevConfigBackupDir -Force -ErrorAction SilentlyContinue
Copy-Item -Path ".\balancer\*" -Destination "$DevConfigBackupDir\balancer" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "Archive creating..." -ForegroundColor Yellow
Compress-Archive -Path "$BackupDir\*" -DestinationPath "scripts/backup/$BackupName.zip" -Force

Remove-Item -Path $BackupDir -Recurse -Force

Write-Host "Reserve copy created: scripts/backup/$BackupName.zip" -ForegroundColor Green