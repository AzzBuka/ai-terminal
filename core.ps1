# core.ps1 - Shared logic for ai-terminal
# Supports: Ollama, LM Studio (OpenAI-compatible)
# License: MIT

function Invoke-OllamaQuery {
    param(
        [string]$QuestionText,
        [string]$Model,
        [string]$OllamaUrl,
        [string]$Backend = "ollama"   # "ollama" or "lmstudio"
    )

    $Prompt = "You are a Windows terminal assistant. The user describes a task in Russian. Reply with ONLY a single CMD or PowerShell command, one line, no explanations, no markdown, no backticks, no comments. Prefer PowerShell over CMD, avoid deprecated tools like wmic. If multiple commands needed, chain them with a pipeline. OS: Windows 11. Task: $QuestionText"

    # Build JSON body depending on backend
    if ($Backend -eq "lmstudio") {
        $Body = @{
            model    = $Model
            messages = @(
                @{ role = "system";  content = "You are a Windows terminal assistant. Reply with ONLY a single CMD or PowerShell command, one line, no explanations, no markdown, no backticks, no comments. Prefer PowerShell over CMD, avoid deprecated tools like wmic. OS: Windows 11." }
                @{ role = "user";    content = $QuestionText }
            )
            temperature = 0.1
            stream      = $false
        } | ConvertTo-Json -Depth 10
    } else {
        $Body = @{
            model   = $Model
            prompt  = $Prompt
            stream  = $false
            options = @{ think = $false }
        } | ConvertTo-Json -Depth 5
    }

    $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Body)

    $WebRequest                = [System.Net.HttpWebRequest]::Create($OllamaUrl)
    $WebRequest.Method         = "POST"
    $WebRequest.ContentType    = "application/json; charset=utf-8"
    $WebRequest.Timeout        = 180000
    $WebRequest.ContentLength  = $Bytes.Length

    $Stream = $WebRequest.GetRequestStream()
    $Stream.Write($Bytes, 0, $Bytes.Length)
    $Stream.Close()

    $WebResponse = $WebRequest.GetResponse()
    $Reader      = New-Object System.IO.StreamReader(
                       $WebResponse.GetResponseStream(),
                       [System.Text.Encoding]::UTF8)
    $RawJson     = $Reader.ReadToEnd()
    $Reader.Close()

    $Parsed = $RawJson | ConvertFrom-Json

    # Extract text depending on backend response format
    if ($Backend -eq "lmstudio") {
        $RawText = $Parsed.choices[0].message.content
    } else {
        $RawText = $Parsed.response
    }

    # Remove <think>...</think> blocks (qwen3 thinking mode)
    $RawText = $RawText -replace '(?s)<think>.*?</think>', ''
    $RawText = $RawText.Trim()

    # Clean markdown wrappers
    $Lines = $RawText -split '[\r\n]+' | ForEach-Object {
        $line = $_.Trim()
        $line = $line -replace '^\x60{3}\w*', ''
        $line = $line -replace '\x60{3}$',    ''
        $line = $line -replace '^\x60|\x60$', ''
        $line.Trim()
    }

    # Find first line that looks like a command
    $Command = $Lines |
        Where-Object { $_ -ne '' -and $_ -match '[-|().\\]' } |
        Select-Object -First 1

    # Fallback: first non-empty line
    if (-not $Command) {
        $Command = $Lines | Where-Object { $_ -ne '' } | Select-Object -First 1
    }

    return $Command
}
