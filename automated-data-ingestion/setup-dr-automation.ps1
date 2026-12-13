# ==================================================
# LEVEL 5 DR - AUTOMATION SETUP
# ==================================================

$ErrorActionPreference = "Stop"

# ==================================================
# CONFIGURATION
# ==================================================

$BasePath = "C:\Users\hp\Level5-DR-Automation"

$PythonScript = Join-Path $BasePath "s3_monitor.py"

$InputFolder = Join-Path $BasePath "Level5-DR-Input"

$LogPath = Join-Path $BasePath "logs"

$VenvPath = Join-Path $BasePath ".venv"

$TaskName = "Level5-DR-S3-Monitor"

$BucketName = "level5-dr-hyderabad-678494329917"

$Region = "ap-south-2"


# ==================================================
# START SETUP
# ==================================================

Write-Host ""
Write-Host "============================================"
Write-Host "       LEVEL 5 DR AUTOMATION SETUP"
Write-Host "============================================"

Write-Host ""


# ==================================================
# STEP 1 - VALIDATE REQUIRED FILES AND FOLDERS
# ==================================================

Write-Host "[1/9] Validating project files..."

if (!(Test-Path $PythonScript)) {
    throw "ERROR: s3_monitor.py not found."
}

if (!(Test-Path $InputFolder)) {
    throw "ERROR: Monitoring input folder not found."
}

New-Item -ItemType Directory -Force -Path $LogPath | Out-Null

Write-Host "Project files validated successfully."


# ==================================================
# STEP 2 - CHECK PYTHON
# ==================================================

Write-Host ""
Write-Host "[2/9] Checking Python installation..."

$PythonCommand = Get-Command python -ErrorAction SilentlyContinue

if (!$PythonCommand) {
    throw "ERROR: Python is not installed or not available in PATH."
}

$PythonVersion = python --version 2>&1

if ($LASTEXITCODE -ne 0) {
    throw "ERROR: Unable to execute Python."
}

Write-Host "Python detected: $PythonVersion"


# ==================================================
# STEP 3 - CHECK AWS CLI
# ==================================================

Write-Host ""
Write-Host "[3/9] Checking AWS CLI installation..."

$AwsCommand = Get-Command aws -ErrorAction SilentlyContinue

if (!$AwsCommand) {
    throw "ERROR: AWS CLI is not installed or not available in PATH."
}

$AwsVersion = aws --version 2>&1

if ($LASTEXITCODE -ne 0) {
    throw "ERROR: AWS CLI execution failed."
}

Write-Host "AWS CLI detected: $AwsVersion"


# ==================================================
# STEP 4 - VALIDATE AWS CREDENTIALS
# ==================================================

Write-Host ""
Write-Host "[4/9] Validating AWS credentials..."

$AwsIdentity = aws sts get-caller-identity --region $Region 2>&1

if ($LASTEXITCODE -ne 0) {
    throw "ERROR: AWS authentication failed. Configure AWS CLI credentials."
}

Write-Host "AWS authentication successful."

Write-Host $AwsIdentity


# ==================================================
# STEP 5 - VALIDATE S3 BUCKET ACCESS
# ==================================================

Write-Host ""
Write-Host "[5/9] Validating S3 bucket access..."

aws s3api head-bucket `
    --bucket $BucketName `
    --region $Region

if ($LASTEXITCODE -ne 0) {
    throw "ERROR: Unable to access the configured S3 bucket."
}

Write-Host "S3 bucket access validated successfully."

Write-Host "Bucket: $BucketName"

Write-Host "Region: $Region"


# ==================================================
# STEP 6 - CREATE PYTHON VIRTUAL ENVIRONMENT
# ==================================================

Write-Host ""
Write-Host "[6/9] Creating Python virtual environment..."

if (!(Test-Path $VenvPath)) {

    python -m venv $VenvPath

    if ($LASTEXITCODE -ne 0) {
        throw "ERROR: Virtual environment creation failed."
    }

    Write-Host "Virtual environment created."

}
else {

    Write-Host "Existing virtual environment detected."

}

$VenvPython = Join-Path $VenvPath "Scripts\python.exe"

if (!(Test-Path $VenvPython)) {
    throw "ERROR: Virtual environment Python executable not found."
}


# ==================================================
# STEP 7 - INSTALL PYTHON DEPENDENCIES
# ==================================================

Write-Host ""
Write-Host "[7/9] Installing Python dependencies..."

& $VenvPython -m pip install --upgrade pip

if ($LASTEXITCODE -ne 0) {
    throw "ERROR: Pip upgrade failed."
}

& $VenvPython -m pip install boto3 watchdog

if ($LASTEXITCODE -ne 0) {
    throw "ERROR: Python package installation failed."
}

Write-Host "Boto3 installed successfully."

Write-Host "Watchdog installed successfully."


# ==================================================
# STEP 8 - REGISTER WINDOWS TASK SCHEDULER
# ==================================================

Write-Host ""
Write-Host "[8/9] Configuring Windows Task Scheduler..."

$Action = New-ScheduledTaskAction `
    -Execute $VenvPython `
    -Argument "`"$PythonScript`"" `
    -WorkingDirectory $BasePath

# Automatically start monitoring when the user logs in.

$Trigger = New-ScheduledTaskTrigger -AtLogOn

$Principal = New-ScheduledTaskPrincipal `
    -UserId "$env:USERDOMAIN\$env:USERNAME" `
    -LogonType Interactive `
    -RunLevel Limited

$Settings = New-ScheduledTaskSettingsSet `
    -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1) `
    -MultipleInstances IgnoreNew

Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $Action `
    -Trigger $Trigger `
    -Principal $Principal `
    -Settings $Settings `
    -Force | Out-Null

Write-Host "Task Scheduler registered successfully."


# ==================================================
# STEP 9 - START MONITORING
# ==================================================

Write-Host ""
Write-Host "[9/9] Starting Watchdog monitoring..."

Start-ScheduledTask -TaskName $TaskName

Start-Sleep -Seconds 3

$TaskStatus = Get-ScheduledTask -TaskName $TaskName

Write-Host "Task Scheduler State: $($TaskStatus.State)"


# ==================================================
# SETUP COMPLETED
# ==================================================

Write-Host ""

Write-Host "============================================"

Write-Host "       AUTOMATION SETUP COMPLETED"

Write-Host "============================================"

Write-Host ""

Write-Host "Monitoring Folder:"

Write-Host $InputFolder

Write-Host ""

Write-Host "S3 Bucket:"

Write-Host $BucketName

Write-Host ""

Write-Host "AWS Region:"

Write-Host $Region

Write-Host ""

Write-Host "Scheduled Task:"

Write-Host $TaskName

Write-Host ""

Write-Host "Monitoring Status:"

Write-Host $TaskStatus.State

Write-Host ""

Write-Host "CSV files added to the monitoring folder will be uploaded to S3."

Write-Host ""

Write-Host "============================================"