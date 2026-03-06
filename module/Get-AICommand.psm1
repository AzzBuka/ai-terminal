# module/Get-AICommand.psm1 - PowerShell Cmdlet variant
# License: MIT

. "$PSScriptRoot\core.ps1"

function Get-AICommand {
    [CmdletBinding()]
    [Alias("ai")]
    param(
        [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
        [string[]]$Question,
        [Parameter(Mandatory=$false)][string]$Model = "qwen2.5-coder:7b",
        [Parameter(Mandatory=$false)][string]$OllamaUrl = "http://localhost:11434/api/generate",
        [Parameter(Mandatory=$false)][switch]$Execute
    )

    $QuestionText = $Question -join ' '
    Write-Verbose "Model:    $Model"
    Write-Verbose "Endpoint: $OllamaUrl"
    Write-Verbose "Task:     $QuestionText"

    try {
        $Command = Invoke-OllamaQuery -QuestionText $QuestionText -Model $Model -OllamaUrl $OllamaUrl

        if (-not $Command) {
            Write-Warning "Ollama returned no command."
            return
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

        return [PSCustomObject]@{
            Question = $QuestionText
            Command  = $Command
            Model    = $Model
        }

    } catch [System.Net.WebException] {
        Write-Error "Cannot connect to Ollama at $OllamaUrl - is Ollama running?"
    } catch {
        $err = $_.Exception.Message
        Write-Error "Error: $err"
    }
}

Export-ModuleMember -Function Get-AICommand -Alias ai
