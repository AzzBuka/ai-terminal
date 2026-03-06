# script/ai.ps1 - Standalone PowerShell script variant
# Usage: .\ai.ps1 <task in Russian>
# License: MIT

param(
    [Parameter(Mandatory=$true, ValueFromRemainingArguments=$true)]
    [string[]]$Question,
    [Parameter(Mandatory=$false)][string]$Model = "qwen2.5-coder:7b",
    [Parameter(Mandatory=$false)][string]$OllamaUrl = "http://localhost:11434/api/generate",
    [Parameter(Mandatory=$false)][switch]$Execute
)

. "$PSScriptRoot\..\core.ps1"

$QuestionText = $Question -join ' '

try {
    $Command = Invoke-OllamaQuery -QuestionText $QuestionText -Model $Model -OllamaUrl $OllamaUrl

    if (-not $Command) {
        Write-Warning "Ollama returned no command."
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
    Write-Error "Cannot connect to Ollama at $OllamaUrl - is Ollama running?"
    exit 1
} catch {
    $err = $_.Exception.Message
    Write-Error "Error: $err"
    exit 1
}
