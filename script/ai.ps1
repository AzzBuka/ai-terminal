# script/ai.ps1 - Standalone PowerShell script variant
# Usage: .\ai.ps1 <task in Russian>
# License: MIT

param(
    [Parameter(Mandatory=$true, ValueFromRemainingArguments=$true)]
    [string[]]$Question,

    [Parameter(Mandatory=$false)]
    [ValidateSet("ollama","lmstudio")]
    [string]$Backend = "ollama",

    [Parameter(Mandatory=$false)]
    [string]$Model,

    [Parameter(Mandatory=$false)]
    [string]$Url,

    [Parameter(Mandatory=$false)]
    [switch]$Execute
)

. "$PSScriptRoot\..\core.ps1"

# Defaults per backend
if ($Backend -eq "lmstudio") {
    if (-not $Model) { $Model = "local-model" }
    if (-not $Url)   { $Url   = "http://localhost:1234/v1/chat/completions" }
} else {
    if (-not $Model) { $Model = "qwen2.5-coder:7b" }
    if (-not $Url)   { $Url   = "http://localhost:11434/api/generate" }
}

$QuestionText = $Question -join ' '

try {
    $Command = Invoke-OllamaQuery -QuestionText $QuestionText -Model $Model -OllamaUrl $Url -Backend $Backend

    if (-not $Command) {
        Write-Warning "No command returned."
        exit 1
    }

    Write-Host ""
    Write-Host "Command:" -ForegroundColor Green
    Write-Host $Command -ForegroundColor Cyan
    Write-Host ""

    if ($Execute) {
        $Confirm = Read-Host "Execute this command? (y/N)"
        if ($Confirm -match '^[yY]$') {
            Write-Host "Running..." -ForegroundColor Yellow
            Invoke-Expression $Command
        } else {
            Write-Host "Cancelled." -ForegroundColor Gray
        }
    }

} catch [System.Net.WebException] {
    Write-Error "Cannot connect to $Backend at $Url - is it running?"
    exit 1
} catch {
    $err = $_.Exception.Message
    Write-Error "Error: $err"
    exit 1
}
