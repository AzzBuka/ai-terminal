# module/Get-AICommand.psm1 - PowerShell Cmdlet variant
# License: MIT

. "$PSScriptRoot\core.ps1"

function Get-AICommand {
    <#
    .SYNOPSIS
        Converts a natural language task description into a Windows CMD or PowerShell command.

    .DESCRIPTION
        Sends a task in Russian to a local Ollama or LM Studio instance and returns
        a ready-to-run CMD or PowerShell command.

    .PARAMETER Question
        Task description in Russian.

    .PARAMETER Backend
        Backend to use: ollama (default) or lmstudio.

    .PARAMETER Model
        Model name. Defaults: ollama=qwen2.5-coder:7b, lmstudio=local-model.

    .PARAMETER Url
        API endpoint. Defaults: ollama=http://localhost:11434/api/generate,
        lmstudio=http://localhost:1234/v1/chat/completions

    .PARAMETER Execute
        Ask for confirmation and execute the returned command.

    .EXAMPLE
        ai как узнать сколько свободного места на диске D

    .EXAMPLE
        ai показать топ процессов по памяти -Backend lmstudio

    .EXAMPLE
        ai перезапустить службу spooler -Execute

    .EXAMPLE
        Get-AICommand "список сетевых адаптеров" -Backend lmstudio -Model "qwen2.5-coder"

    .NOTES
        Ollama:    https://ollama.com
        LM Studio: https://lmstudio.ai
    #>

    [CmdletBinding()]
    [Alias("ai")]
    param(
        [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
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

    # Defaults per backend
    if ($Backend -eq "lmstudio") {
        if (-not $Model) { $Model = "local-model" }
        if (-not $Url)   { $Url   = "http://localhost:1234/v1/chat/completions" }
    } else {
        if (-not $Model) { $Model = "qwen2.5-coder:7b" }
        if (-not $Url)   { $Url   = "http://localhost:11434/api/generate" }
    }

    $QuestionText = $Question -join ' '

    Write-Verbose "Backend:  $Backend"
    Write-Verbose "Model:    $Model"
    Write-Verbose "Endpoint: $Url"
    Write-Verbose "Task:     $QuestionText"

    try {
        $Command = Invoke-OllamaQuery -QuestionText $QuestionText -Model $Model -OllamaUrl $Url -Backend $Backend

        if (-not $Command) {
            Write-Warning "No command returned."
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
            Backend  = $Backend
        }

    } catch [System.Net.WebException] {
        Write-Error "Cannot connect to $Backend at $Url - is it running?"
    } catch {
        $err = $_.Exception.Message
        Write-Error "Error: $err"
    }
}

Export-ModuleMember -Function Get-AICommand -Alias ai
