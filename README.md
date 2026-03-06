# ai-terminal

A Windows terminal AI assistant that converts natural language task descriptions into ready-to-run CMD / PowerShell commands using a local AI backend.

Supports **Ollama** and **LM Studio**.

```powershell
PS> ai как узнать сколько свободного места на диске D

Command:
Get-PSDrive D | Select-Object @{N='Free GB';E={[math]::Round($_.Free/1GB,2)}}
```

Available in two variants:

| Variant | File | Usage |
|---|---|---|
| Standalone script | `script/ai.ps1` | Copy anywhere, run directly |
| PowerShell cmdlet | `module/` | Install as module, use as `ai` or `Get-AICommand` |

---

## Repository structure

```
ai-terminal/
├── core.ps1                    # Shared logic (query + response parser)
├── Install.ps1                 # Installer
│
├── script/
│   └── ai.ps1                  # Standalone script
│
├── module/
│   ├── Get-AICommand.psm1      # PowerShell cmdlet
│   └── Get-AICommand.psd1      # Module manifest
│
├── LICENSE
└── .gitignore
```

---

## Requirements

- Windows 10 / 11
- PowerShell 5.1+
- **Ollama** running locally — https://ollama.com  
  _or_  
  **LM Studio** running locally — https://lmstudio.ai

---

## Installation

### 1. Install a backend and load a model

**Ollama:**
```powershell
ollama pull qwen2.5-coder:7b
```

**LM Studio:**  
Download from https://lmstudio.ai, load any model, enable **Local Server** (default port 1234).

Recommended models:

| Model | RAM | Notes |
|---|---|---|
| `qwen2.5-coder:7b` | ~6 GB | Recommended — fast and accurate |
| `qwen2.5-coder:14b` | ~10 GB | More accurate |
| `deepseek-coder-v2:16b` | ~12 GB | Best quality |

### 2. Clone and install

```powershell
git clone https://github.com/YOUR_USERNAME/ai-terminal.git
cd ai-terminal
Get-ChildItem -Recurse | Unblock-File
.\Install.ps1
```

Install only one variant:
```powershell
.\Install.ps1 -Mode Script    # script only
.\Install.ps1 -Mode Module    # cmdlet only
.\Install.ps1 -Mode Both      # default
```

---

## Usage

```powershell
ai <task in Russian> [-Backend ollama|lmstudio] [-Model <name>] [-Url <endpoint>] [-Execute]
```

### Parameters

| Parameter | Default (Ollama) | Default (LM Studio) | Description |
|---|---|---|---|
| `-Backend` | `ollama` | `lmstudio` | Backend to use |
| `-Model` | `qwen2.5-coder:7b` | `local-model` | Model name |
| `-Url` | `http://localhost:11434/api/generate` | `http://localhost:1234/v1/chat/completions` | API endpoint |
| `-Execute` | off | off | Ask to run the command |

### Examples

```powershell
# Ollama (default)
ai как узнать сколько свободного места на диске D

# LM Studio
ai показать топ процессов по памяти -Backend lmstudio

# LM Studio with specific model
ai список сетевых адаптеров -Backend lmstudio -Model "qwen2.5-coder"

# Auto-execute with confirmation
ai перезапустить службу spooler -Execute

# Verbose — show backend, model, endpoint
ai узнать внешний ip адрес -Verbose

# Pipe command to clipboard (cmdlet only)
ai найти файлы больше 1гб | Select-Object -ExpandProperty Command | clip
```

### Cmdlet help

```powershell
Get-Help Get-AICommand -Full
Get-Help Get-AICommand -Examples
```

### Output object (cmdlet only)

```
Question : показать топ процессов по памяти
Command  : Get-Process | Sort-Object WorkingSet -Descending | Select-Object -First 10
Model    : qwen2.5-coder:7b
Backend  : ollama
```

---

## Auto-load cmdlet on startup

```powershell
Add-Content $PROFILE "`nImport-Module Get-AICommand"
```

---

## Notes

- The script **only suggests** a command. You decide whether to run it.
- `-Execute` asks for `y/N` confirmation before running anything.
- LM Studio must have **Local Server** enabled before use.

---

## License

[MIT](LICENSE)
