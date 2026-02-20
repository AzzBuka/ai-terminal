# ai-terminal

A lightweight PowerShell terminal assistant for Windows that converts natural language task descriptions into ready-to-run CMD / PowerShell commands using a local [Ollama](https://ollama.com) model.

```
ai.ps1 как узнать сколько свободного места на диске D

Command:
Get-PSDrive D | Select-Object @{N='Free GB';E={[math]::Round($_.Free/1GB,2)}}
```

---

## Requirements

- Windows 10 / 11
- PowerShell 5.1+
- [Ollama](https://ollama.com) running locally on `http://localhost:11434`
- A compatible model pulled in Ollama (see below)

---

## Installation

### 1. Install Ollama

Download and install from [https://ollama.com](https://ollama.com), then pull a model:

```powershell
ollama pull qwen2.5-coder:7b
```

> Recommended models (best to good):
> - `qwen2.5-coder:7b` — best balance of speed and accuracy for terminal tasks
> - `qwen2.5-coder:14b` — more accurate, requires ~10 GB RAM
> - `deepseek-coder-v2:16b` — very accurate, requires ~12 GB RAM

### 2. Download the script

```powershell
git clone https://github.com/YOUR_USERNAME/ai-terminal.git
cd ai-terminal
```

Or download `ai.ps1` directly.

### 3. Allow script execution (if needed)

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

### 4. (Optional) Add to PATH

To call `ai` from anywhere, add the script folder to your `$env:PATH` in your PowerShell profile:

```powershell
# Add to $PROFILE
$env:PATH += ";C:\path\to\ai-terminal"
```

---

## Usage

```powershell
.\ai.ps1 <task description in Russian>
```

**Examples:**

```powershell
.\ai.ps1 как узнать сколько свободного места на диске D
.\ai.ps1 показать список запущенных процессов отсортированных по памяти
.\ai.ps1 найти все файлы больше 1гб на диске C
.\ai.ps1 узнать внешний ip адрес
.\ai.ps1 перезапустить службу spooler
```

The script prints the suggested command — **you copy and run it yourself.**

---

## Configuration

Open `ai.ps1` and edit the variables at the top:

| Variable     | Default                          | Description              |
|--------------|----------------------------------|--------------------------|
| `$OllamaUrl` | `http://localhost:11434/api/generate` | Ollama API endpoint |
| `$Model`     | `qwen2.5-coder:7b`               | Model name               |

---

## How it works

1. Your natural language task is embedded into an English system prompt
2. The prompt is sent to Ollama via HTTP (no external dependencies)
3. The response is cleaned of markdown, backticks, and `<think>` blocks
4. The first command-like line is printed to the console

---

## License

[MIT](LICENSE)
