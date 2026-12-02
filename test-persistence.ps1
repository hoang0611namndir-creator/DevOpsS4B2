# Demo: data in PostgreSQL survives `docker compose down` + `docker compose up`
# Usage (PowerShell, in this folder): .\test-persistence.ps1

function Invoke-Step([string]$cmd) {
    Write-Host "PS> $cmd" -ForegroundColor Yellow
    Invoke-Expression $cmd
}

Invoke-Step 'Invoke-RestMethod -Method Post http://localhost:8080/api/products -ContentType "application/json" -Body ''{"name":"Ban phim co","price":890000}'' | ConvertTo-Json -Compress'
Invoke-Step 'Invoke-RestMethod http://localhost:8080/api/products | ConvertTo-Json -Compress'

Invoke-Step 'docker compose down 2>&1 | Select-String "Removed"'
Invoke-Step 'docker volume ls --filter name=postgres_data'

Invoke-Step 'docker compose up -d 2>&1 | Select-String "Healthy|Started"'
Start-Sleep 12

Invoke-Step 'docker compose exec postgres psql -U admin -d storex_db -c "SELECT * FROM products;"'
Invoke-Step 'Invoke-RestMethod http://localhost:8080/api/products | ConvertTo-Json -Compress'
