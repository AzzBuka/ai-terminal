# ai-terminal

A Windows terminal AI assistant that converts natural language task descriptions into ready-to-run CMD / PowerShell commands using a local [Ollama](https://ollama.com) model.

Available in two variants — use whichever fits your workflow:

| Variant | File | Usage |
|---|---|---|
| Standalone script | `script/ai.ps1` | Copy anywhere, run directly |
| PowerShell cmdlet | `module/` | Install as module, use as `ai` or `Get-AICommand` |

```powershell
PS> ai как узнать сколько свободного места на диске D

Command:
Get-PSDrive D | Select-Object @{N='Free GB';E={[math]::Round($_.Free/1GB,2)}}
```

---

## Repository structure

```
ai-terminal/
├── core.ps1                    # Shared logic (Ollama query + response parser)
├── Install.ps1                 # Interactive installer for both variants
│
├── script/
│   └── ai.ps1                  # Standalone script — works without installation
│
├── module/
│   ├── Get-AICommand.psm1      # PowerShell module
│   └── Get-AICommand.psd1      # Module manifest
│
├── LICENSE
└── .gitignore
```

---

## Requirements

- Windows 10 / 11
- PowerShell 5.1+
- [Ollama](https://ollama.com) running locally on `http://localhost:11434`

---

## Installation

### Option 1 — Automatic (both variants)

```powershell
git clone https://github.com/YOUR_USERNAME/ai-terminal.git
cd ai-terminal
.\Install.ps1
```

Install only one variant:
```powershell
.\Install.ps1 -Mode Script    # script only
.\Install.ps1 -Mode Module    # cmdlet only
.\Install.ps1 -Mode Both      # default
```

### Option 2 — Manual (script)

Just copy `script/ai.ps1` and `core.ps1` to any folder and run:
```powershell
.\ai.ps1 как узнать сколько свободного места на диске D
```

### Option 3 — Manual (module)

```powershell
$Dest = "$([Environment]::GetFolderPath('MyDocuments'))\PowerShell\Modules\Get-AICommand"
New-Item -ItemType Directory -Force -Path $Dest
Copy-Item module\Get-AICommand.psm1, module\Get-AICommand.psd1, core.ps1 -Destination $Dest
Import-Module Get-AICommand
```

---

## Ollama setup

```powershell
# Install Ollama from https://ollama.com, then pull a model:
ollama pull qwen2.5-coder:7b
```

Recommended models:

| Model | RAM | Notes |
|---|---|---|
| `qwen2.5-coder:7b` | ~6 GB | Recommended — fast and accurate |
| `qwen2.5-coder:14b` | ~10 GB | More accurate |
| `deepseek-coder-v2:16b` | ~12 GB | Best quality |

---

## Usage

Both variants share the same parameters:

```powershell
ai <task in Russian> [-Model <model>] [-OllamaUrl <url>] [-Execute]
```

### Examples

```powershell
# Free disk space
ai как узнать сколько свободного места на диске D

# Top processes by memory
ai показать топ процессов по памяти

# Find large files
ai найти все файлы больше 1гб на диске C

# External IP
ai узнать внешний ip адрес

# Restart a service with auto-execute
ai перезапустить службу spooler -Execute

# Use a different model
ai список активных сетевых соединений -Model qwen2.5-coder:14b

# Verbose output
ai показать список служб -Verbose

# Pipe the command to clipboard (cmdlet only)
ai найти большие файлы | Select-Object -ExpandProperty Command | clip
```

### Parameters

| Parameter | Default | Description |
|---|---|---|
| `-Question` | required | Task description in Russian |
| `-Model` | `qwen2.5-coder:7b` | Ollama model name |
| `-OllamaUrl` | `http://localhost:11434/api/generate` | Ollama API endpoint |
| `-Execute` | off | Ask to run the suggested command |

---

## Cmdlet-only features

```powershell
# Built-in help
Get-Help Get-AICommand -Full
Get-Help Get-AICommand -Examples

# Returns PSCustomObject for pipeline use
ai показать список служб | Select-Object Command
```

Output object:
```
Question : показать список служб
Command  : Get-Service | Sort-Object Status -Descending | Format-Table -AutoSize
Model    : qwen2.5-coder:7b
```

---

## Notes

- The script **only suggests** a command. You decide whether to run it.
- `-Execute` flag asks for `y/N` confirmation before running anything.
- Works with any Ollama-compatible model.

---

## License

[MIT](LICENSE)
