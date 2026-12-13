# GitHub Application Repository Path
$SourcePath = "C:\Users\hp\Level5-DR-Application"

# Terraform Lambda Module Path
$DestinationPath = "C:\Users\hp\Level5-Terraform-DR\modules\lambda"

Write-Host "Starting Lambda application code synchronization..."

# Check GitHub repository folder
if (!(Test-Path $SourcePath)) {
    Write-Error "GitHub repository folder not found!"
    exit 1
}

# Retrieve latest code from GitHub
Set-Location $SourcePath
git pull origin main

if ($LASTEXITCODE -ne 0) {
    Write-Error "Git pull failed. Stopping synchronization."
    exit 1
}

# Copy app.py to Terraform Lambda module
Copy-Item "$SourcePath\app.py" "$DestinationPath\app.py" -Force

Write-Host "Lambda application code synchronized successfully!"
Write-Host "Destination: $DestinationPath\app.py"
