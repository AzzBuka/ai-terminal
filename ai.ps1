# ai.ps1 - Windows Terminal AI Assistant via Ollama
# https://github.com/YOUR_USERNAME/ai-terminal
# License: MIT

param(
    [Parameter(Mandatory=$true, ValueFromRemainingArguments=$true)]
    [string[]]$Question
)

# --- Configuration ---
$OllamaUrl    = "http://localhost:11434/api/generate"
$Model        = "qwen2.5-coder:7b"   # Change to any model available in your Ollama
$QuestionText = $Question -join ' '

$Prompt = "You are a Windows terminal assistant. The user describes a task in Russian. Reply with ONLY a single CMD or PowerShell command, one line, no explanations, no markdown, no backticks, no comments. Prefer PowerShell over CMD, avoid deprecated tools like wmic. If multiple commands needed, chain them with a pipeline. OS: Windows 11. Task: $QuestionText"

try {
    $Body = @{
        model   = $Model
        prompt  = $Prompt
        stream  = $false
        options = @{ think = $false }   # Disable thinking mode (Ollama 0.9+)
    } | ConvertTo-Json -Depth 5

    $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Body)

    $WebRequest = [System.Net.HttpWebRequest]::Create($OllamaUrl)
    $WebRequest.Method        = "POST"
    $WebRequest.ContentType   = "application/json; charset=utf-8"
    $WebRequest.Timeout       = 180000
    $WebRequest.ContentLength = $Bytes.Length

    $Stream = $WebRequest.GetRequestStream()
    $Stream.Write($Bytes, 0, $Bytes.Length)
    $Stream.Close()

    $WebResponse = $WebRequest.GetResponse()
    $Reader      = New-Object System.IO.StreamReader($WebResponse.GetResponseStream(), [System.Text.Encoding]::UTF8)
    $RawJson     = $Reader.ReadToEnd()
    $Reader.Close()

    $Parsed  = $RawJson | ConvertFrom-Json
    $RawText = $Parsed.response

    # Remove <think>...</think> blocks (qwen3 thinking mode)
    $RawText = $RawText -replace '(?s)<think>.*?</think>', ''
    $RawText = $RawText.Trim()

    # Clean markdown wrappers
    $Lines = $RawText -split '[\r\n]+' | ForEach-Object {
        $line = $_.Trim()
        $line = $line -replace '^\x60{3}\w*', ''
        $line = $line -replace '\x60{3}$', ''
        $line = $line -replace '^\x60|\x60$', ''
        $line.Trim()
    }

    # Find a line that looks like a command (contains dash, pipe, brackets, dot)
    $Command = $Lines |
        Where-Object { $_ -ne '' -and $_ -match '[-|().\\]' } |
        Select-Object -First 1

    # Fallback: first non-empty line
    if (-not $Command) {
        $Command = $Lines | Where-Object { $_ -ne '' } | Select-Object -First 1
    }

    if ($Command) {
        Write-Host ""
        Write-Host "Command:" -ForegroundColor Green
        Write-Host $Command -ForegroundColor Cyan
    } else {
        Write-Warning "Ollama returned no command. Raw response:"
        Write-Host $RawText
    }

} catch {
    Write-Error "Error: $($_.Exception.Message)"
    exit 1
}
