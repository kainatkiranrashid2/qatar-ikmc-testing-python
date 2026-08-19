<#
    Builds the ikmc-api PyInstaller onedir bundle into dist\ikmc-api\.
    Creates/reuses a local .venv, installs deps (CPU-only torch), runs
    PyInstaller against build.spec, then stages the EasyOCR model weights.
#>

# Deliberately NOT setting $ErrorActionPreference = "Stop": PyInstaller and
# pip write normal INFO/progress lines to stderr, which PowerShell 5.1 would
# otherwise convert into terminating NativeCommandError exceptions. Native
# command failures are instead checked explicitly via $LASTEXITCODE below.

function Invoke-Checked {
    param([string]$Description, [scriptblock]$Command)
    & $Command
    if ($LASTEXITCODE -ne 0) {
        throw "$Description failed with exit code $LASTEXITCODE"
    }
}

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$VenvDir  = Join-Path $RepoRoot ".venv"
$VenvPy   = Join-Path $VenvDir "Scripts\python.exe"

# 1. Create the venv if it doesn't exist yet.
if (-not (Test-Path $VenvPy)) {
    Write-Host "Creating venv at $VenvDir..."
    $BasePython = (Get-Command python).Source
    Invoke-Checked "venv creation" { & $BasePython -m venv $VenvDir }
}

# 2. Install/upgrade deps into the venv.
Write-Host "Upgrading pip..."
Invoke-Checked "pip upgrade" { & $VenvPy -m pip install --upgrade pip }

Write-Host "Installing CPU-only torch/torchvision..."
Invoke-Checked "torch install" { & $VenvPy -m pip install torch==2.5.1 torchvision==0.20.1 --index-url https://download.pytorch.org/whl/cpu }

Write-Host "Installing project requirements..."
Invoke-Checked "requirements install" { & $VenvPy -m pip install -r (Join-Path $RepoRoot "requirements.txt") }

# 3. Build.
Write-Host "Running PyInstaller..."
Push-Location $RepoRoot
try {
    Invoke-Checked "PyInstaller build" { & $VenvPy -m PyInstaller build.spec --clean --noconfirm }
} finally {
    Pop-Location
}

# 4. Stage EasyOCR model weights so the frozen app never hits the network.
$SrcModelDir = Join-Path $env:USERPROFILE ".EasyOCR\model"
$DstModelDir = Join-Path $RepoRoot "dist\ikmc-api\_internal\easyocr_models"

if (-not (Test-Path $SrcModelDir)) {
    throw "EasyOCR model directory not found at $SrcModelDir. Run the app once from source first so it downloads the weights, then re-run this script."
}

Write-Host "Copying EasyOCR models from $SrcModelDir to $DstModelDir..."
New-Item -ItemType Directory -Force -Path $DstModelDir | Out-Null
Copy-Item -Path (Join-Path $SrcModelDir "*") -Destination $DstModelDir -Recurse -Force

Write-Host "Build complete: dist\ikmc-api\ikmc-api.exe"
