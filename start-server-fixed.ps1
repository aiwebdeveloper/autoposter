#!/usr/bin/env pwsh
# AutoPost Pro - Local Server (PowerShell)
# Run: .\start-server-fixed.ps1

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "    AutoPost Pro - Local Server" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Check if Python is installed
$pythonCheck = python --version 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Python not found." -ForegroundColor Red
    Write-Host "Install Python 3 from: https://python.org" -ForegroundColor Yellow
    Write-Host "Make sure to check 'Add Python to PATH'" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "[OK] Python found: $pythonCheck" -ForegroundColor Green
Write-Host ""
Write-Host "Starting local server..." -ForegroundColor Green
Write-Host ""
Write-Host "Your app will be available at:" -ForegroundColor Cyan
Write-Host "  http://localhost:8000" -ForegroundColor Yellow
Write-Host ""
Write-Host "Files being served from: $(Get-Location)" -ForegroundColor Gray
Write-Host ""
Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Gray
Write-Host ""

python -m http.server 8000
