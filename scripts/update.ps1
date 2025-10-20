#!/usr/bin/env pwsh

Write-Host "Services update.." -ForegroundColor Green

Set-Location $PSScriptRoot/..

Write-Host "Update frontend.." -ForegroundColor Yellow
docker compose build --no-cache frontend

Write-Host "Update backend.." -ForegroundColor Yellow
docker compose build --no-cache backend

Write-Host "Data base migration.." -ForegroundColor Yellow
docker compose run --rm backend npm run strapi -- migrations:apply

Write-Host "Restart services.." -ForegroundColor Yellow
docker compose up -d

Write-Host "Update complete" -ForegroundColor Green