# Install.ps1 - Installer for ai-terminal
# Run from the repo root: .\Install.ps1
# License: MIT
#
# If blocked by ExecutionPolicy, first run:
#   Get-ChildItem -Recurse | Unblock-File
#   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force

param(
    [ValidateSet("Module", "Script", "Both")]
    [string]$Mode = "Both"
)

$RepoRoot   = $PSScriptRoot
$DocsDir    = [Environment]::GetFolderPath('MyDocuments')
$ModuleDir  = "$DocsDir\WindowsPowerShell\Modules\Get-AICommand"
$ScriptDir  = "$DocsDir\WindowsPowerShell\Scripts"

function Install-ScriptVariant {
    $src_ai   = "$RepoRoot\script\ai.ps1"
    $src_core = "$RepoRoot\core.ps1"

    if (-not (Test-Path $src_ai))   { Write-Host "[ERROR] Not found: $src_ai"   -ForegroundColor Red; return }
    if (-not (Test-Path $src_core)) { Write-Host "[ERROR] Not found: $src_core" -ForegroundColor Red; return }

    New-Item -ItemType Directory -Force -Path $ScriptDir | Out-Null

    Copy-Item $src_ai   "$ScriptDir\ai.ps1"   -Force
    Copy-Item $src_core "$ScriptDir\core.ps1" -Force
    Unblock-File "$ScriptDir\ai.ps1"
    Unblock-File "$ScriptDir\core.ps1"

    # Fix relative core.ps1 path for installed location
    $fixed = (Get-Content "$ScriptDir\ai.ps1" -Raw) -replace [regex]::Escape('$PSScriptRoot\..\core.ps1'), ('$PSScriptRoot\core.ps1')
    Set-Content "$ScriptDir\ai.ps1" -Value $fixed -Encoding UTF8

    Write-Host "[OK] Script installed: $ScriptDir\ai.ps1" -ForegroundColor Green
    Write-Host "     Usage: ai.ps1 <task in Russian>" -ForegroundColor Gray

    $UserPath = [Environment]::GetEnvironmentVariable("PATH", "User")
    if ($UserPath -notlike "*$ScriptDir*") {
        [Environment]::SetEnvironmentVariable("PATH", "$UserPath;$ScriptDir", "User")
        Write-Host "[OK] Added to PATH. Restart terminal to use 'ai.ps1' from anywhere." -ForegroundColor Green
    }
}

function Install-ModuleVariant {
    $src_psm1 = "$RepoRoot\module\Get-AICommand.psm1"
    $src_psd1 = "$RepoRoot\module\Get-AICommand.psd1"
    $src_core = "$RepoRoot\core.ps1"

    if (-not (Test-Path $src_psm1)) { Write-Host "[ERROR] Not found: $src_psm1" -ForegroundColor Red; return }
    if (-not (Test-Path $src_psd1)) { Write-Host "[ERROR] Not found: $src_psd1" -ForegroundColor Red; return }
    if (-not (Test-Path $src_core)) { Write-Host "[ERROR] Not found: $src_core" -ForegroundColor Red; return }

    New-Item -ItemType Directory -Force -Path $ModuleDir | Out-Null

    Copy-Item $src_psm1 "$ModuleDir\Get-AICommand.psm1" -Force
    Copy-Item $src_psd1 "$ModuleDir\Get-AICommand.psd1" -Force
    Copy-Item $src_core "$ModuleDir\core.ps1"           -Force
    Unblock-File "$ModuleDir\Get-AICommand.psm1"
    Unblock-File "$ModuleDir\Get-AICommand.psd1"
    Unblock-File "$ModuleDir\core.ps1"

    # Fix relative core.ps1 path for installed location (no parent folder needed)
    $fixed = (Get-Content "$ModuleDir\Get-AICommand.psm1" -Raw) -replace [regex]::Escape('$PSScriptRoot\..\core.ps1'), ('$PSScriptRoot\core.ps1')
    Set-Content "$ModuleDir\Get-AICommand.psm1" -Value $fixed -Encoding UTF8

    Write-Host "[OK] Module installed: $ModuleDir" -ForegroundColor Green
    Write-Host "     Usage: ai <task in Russian>" -ForegroundColor Gray
    Write-Host "     Add to profile: Import-Module Get-AICommand" -ForegroundColor Gray
}

# Ensure scripts can run
$pol = Get-ExecutionPolicy -Scope CurrentUser
if ($pol -eq 'Restricted') {
    Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force
    Write-Host "[OK] ExecutionPolicy set to RemoteSigned" -ForegroundColor Green
}

Write-Host ""
Write-Host "=== ai-terminal installer ===" -ForegroundColor Cyan
Write-Host ""

switch ($Mode) {
    "Script" { Install-ScriptVariant }
    "Module" { Install-ModuleVariant }
    "Both"   { Install-ScriptVariant; Install-ModuleVariant }
}

Write-Host ""
Write-Host "Done. Make sure Ollama is running: ollama serve" -ForegroundColor Cyan
