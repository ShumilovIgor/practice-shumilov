param()

$ErrorActionPreference = "Stop"
Write-Host "==> Start stack (pull/build/up)" -ForegroundColor Cyan

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
  Write-Error "Docker не найден в PATH. Установи/запусти Docker Desktop."
  exit 1
}
try { docker compose version | Out-Null } catch {
  Write-Error "Команда 'docker compose' недоступна. Обнови Docker Desktop."
  exit 1
}

if (-not (Test-Path ".env")) {
  Write-Error "Файл .env не найден в корне. Создай его из .env.example и заполни."
  exit 1
}


Write-Host "Pull images..." -ForegroundColor Yellow
docker compose pull

Write-Host "Build frontend..." -ForegroundColor Yellow
docker compose build frontend

Write-Host "Up stack..." -ForegroundColor Yellow
docker compose up -d

Write-Host ""
Write-Host "Containers status:" -ForegroundColor Green
docker compose ps

Write-Host ""
Write-Host "Open: http://localhost/   (Astro)" -ForegroundColor Green
Write-Host "Open: http://localhost/api (Strapi via HAProxy)" -ForegroundColor Green
Write-Host "Open: http://localhost:8404/ (HAProxy stats)" -ForegroundColor Green
