# Local AI Workstation Runbook (Linux Mint 27)

**Hardware:** Ryzen 7 5800X | 32 GB DDR4-3200 (Dual-Channel A2/B2) | NVIDIA RTX 3060 (12 GB VRAM)

> **Exclusive VRAM Rule:** Only run **one** local inference backend at a time—either **Ollama** (`:11434`) or **Strata** (`:8080`)—so the active model stays resident in your RTX 3060's 12 GB VRAM without CPU offloading.

---

## 1. Ollama Service & Model Management (`:11434`)

### Start, Stop & Check Service Status
```bash
# Check if Ollama systemd service is active
systemctl is-active ollama

# Start / stop / restart Ollama service
sudo systemctl start ollama
sudo systemctl stop ollama
sudo systemctl restart ollama
```

### Load, Unload & Inspect Active Models
```bash
# Check which models are currently loaded in VRAM/RAM
ollama ps

# List all pulled/created models on disk
ollama list

# Interactive session (type /bye to exit; model stays in VRAM until keep_alive expires)
ollama run qwen3:14b-16k

# Silently preload into VRAM for 2 hours (for OpenCode, Hermes, or terminal pipes)
curl -s [http://127.0.0.1:11434/api/generate](http://127.0.0.1:11434/api/generate) -d '{"model": "qwen3:14b-16k", "keep_alive": "2h"}' > /dev/null

# Immediately unload a model from VRAM (run before launching Strata)
ollama stop qwen3:14b-16k
```

### Create Custom Context-Sized Ollama Models
```bash
# Build a 32K-context Qwen3 8B variant for multi-tool agents
ollama pull qwen3:8b
printf 'FROM qwen3:8b\nPARAMETER num_ctx 32768\n' > /tmp/Modelfile.qwen3-8b
ollama create qwen3:8b-32k -f /tmp/Modelfile.qwen3-8b
rm -f /tmp/Modelfile.qwen3-8b
```

---

## 2. Strata MoE Inference Engine (`:8080`)

### Preview, Launch & Health-Check Models
```bash
# Preview exact storage path, download size, and memory plan before downloading
strata launch --family qwen4-35b-a3b --model Compact --context 65536 --plan

# Launch Qwen4-35B-A3B Compact (best 32 GB RAM + 12 GB VRAM all-rounder)
strata launch --family qwen4-35b-a3b --model Compact --context 65536 --yes --no-tui

# Alternative: Launch Inkling-2-Mini (SQ-10 or SQ-20)
strata launch --family inkling --model SQ-10 --no-tui
strata launch --family inkling-2-mini --model SQ-20 --context 65536 --yes --no-tui

# Verify Strata server health & active model ID on port 8080
strata doctor --live
curl -sf [http://127.0.0.1:8080/v1/models](http://127.0.0.1:8080/v1/models) && echo "Strata UP" || echo "Strata DOWN"
curl -s [http://127.0.0.1:8080/v1/models](http://127.0.0.1:8080/v1/models) | jq -r '.data[0].id'
```
*(In interactive TUI mode, press `q` to quit Strata and release VRAM.)*

---

## 3. Agent Harnesses (Hermes & OpenCode)

### Configure Hermes (`~/.hermes/config.yaml`)
```bash
cat > ~/.hermes/config.yaml <<'EOF'
providers:
  strata:
    api: "[http://127.0.0.1:8080/v1](http://127.0.0.1:8080/v1)"
    api_key: "local"
    transport: "chat_completions"
  ollama:
    api: "[http://127.0.0.1:11434/v1](http://127.0.0.1:11434/v1)"
    api_key: "ollama"
    transport: "chat_completions"

model:
  default: "qwen4-35b-a3b-compact"
  provider: "custom:strata"
  context_length: 131072

toolsets:
  enabled:
    - file
    - terminal
    - skills
    - memory
EOF
```

### Run Hermes & OpenCode
```bash
# Launch interactive Hermes TUI inside your project
cd ~/projects/hifz-tracker-project
hermes

# One-shot non-interactive Hermes query
hermes chat -q "List the files in ./hifz-tracker and inspect the main entry point to summarize the stack."

# Useful interactive Hermes slash commands:
# /new       -> Reset conversation history
# /compress  -> Summarize/trim long context
# /model     -> Check or switch active model

# Launch OpenCode TUI
cd ~/projects/hifz-tracker-project && opencode
```

---

## 4. Hardware, GPU & RAM Diagnostics

### GPU & System Memory Checks
```bash
# Check RTX 3060 VRAM allocation & active GPU processes
nvidia-smi

# Check total, used, and available system RAM
free -h

# Verify dual-channel slot detection, capacity, speed (MT/s), part numbers & voltage
sudo dmidecode -t memory | grep -E "Size:|Speed:|Locator:"
sudo dmidecode -t memory | grep -E "Size:|Part Number:|Manufacturer:|Configured Voltage:"
```

### Userspace RAM Stability Test (`memtester`)
```bash
sudo apt update && sudo apt install -y memtester
sudo memtester 26G 1
```
