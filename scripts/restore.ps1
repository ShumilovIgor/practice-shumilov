#!/usr/bin/env pwsh

param(
    [string]$BackupFile = ""
)

Set-Location $PSScriptRoot/..

if (-not $BackupFile) {
    $LatestBackup = Get-ChildItem "scripts/backup/*.zip" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $LatestBackup) {
        Write-Host "Did not find reserve copy" -ForegroundColor Red
        exit 1
    }
    $BackupFile = $LatestBackup.Name
}

Write-Host "Restore from reserve copy: $BackupFile" -ForegroundColor Green

docker compose down

$RestoreDir = "scripts/restore_temp"
Remove-Item -Path $RestoreDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $RestoreDir | Out-Null

Expand-Archive -Path "scripts/backup/$BackupFile" -DestinationPath $RestoreDir -Force

Write-Host "Restore data base.." -ForegroundColor Yellow
docker compose up -d postgres
Start-Sleep -Seconds 10

# Очищаем базу данных перед восстановлением
Write-Host "Cleaning database..." -ForegroundColor Yellow
docker compose exec -T postgres psql -U admin testdb -c "
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
GRANT ALL ON SCHEMA public TO admin;
GRANT ALL ON SCHEMA public TO public;
"

# Восстанавливаем базу данных
Write-Host "Restoring database..." -ForegroundColor Yellow
Get-Content "$RestoreDir/database_backup.sql" | docker compose exec -T postgres psql -U admin testdb

Write-Host "Files restore.." -ForegroundColor Yellow

# Копируем конфигурацию бэкенда
if (Test-Path "$RestoreDir/backend_config") {
    Remove-Item -Path ".\backend\config\*" -Recurse -Force -ErrorAction SilentlyContinue
    Copy-Item -Path "$RestoreDir\backend_config\*" -Destination ".\backend\config\" -Recurse -Force
}

# Копируем файлы фронтенда
if (Test-Path "$RestoreDir/frontend") {
    # Копируем отдельные файлы
    if (Test-Path "$RestoreDir\frontend\package.json") {
        Copy-Item -Path "$RestoreDir\frontend\package.json" -Destination ".\frontend\" -Force
    }
    if (Test-Path "$RestoreDir\frontend\astro.config.mjs") {
        Copy-Item -Path "$RestoreDir\frontend\astro.config.mjs" -Destination ".\frontend\" -Force
    }
    
    # Копируем папки
    if (Test-Path "$RestoreDir\frontend\src") {
        Remove-Item -Path ".\frontend\src\*" -Recurse -Force -ErrorAction SilentlyContinue
        Copy-Item -Path "$RestoreDir\frontend\src\*" -Destination ".\frontend\src\" -Recurse -Force
    }
    if (Test-Path "$RestoreDir\frontend\public") {
        Remove-Item -Path ".\frontend\public\*" -Recurse -Force -ErrorAction SilentlyContinue
        Copy-Item -Path "$RestoreDir\frontend\public\*" -Destination ".\frontend\public\" -Recurse -Force
    }
}

# Копируем конфигурационные файлы
if (Test-Path "$RestoreDir/dev-config") {
    $DevConfigItems = Get-ChildItem "$RestoreDir/dev-config" -File
    foreach ($Item in $DevConfigItems) {
        Copy-Item -Path $Item.FullName -Destination ".\" -Force
    }
    
    if (Test-Path "$RestoreDir\dev-config\haproxy") {
        Remove-Item -Path ".\haproxy\*" -Recurse -Force -ErrorAction SilentlyContinue
        Copy-Item -Path "$RestoreDir\dev-config\haproxy\*" -Destination ".\haproxy\" -Recurse -Force
    }
}

Remove-Item -Path $RestoreDir -Recurse -Force

docker compose up -d

Write-Host "Restore complete" -ForegroundColor Green