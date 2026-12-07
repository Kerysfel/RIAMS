#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
export OLLAMA_MODEL="${OLLAMA_MODEL:-qwen3:4b-instruct}"
if ! curl -fsS --max-time 3 http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  nohup ollama serve > .ollama.log 2>&1 < /dev/null &
  for i in $(seq 1 30); do
    if curl -fsS --max-time 2 http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then break; fi
    sleep 1
  done
fi
curl -fsS --max-time 5 http://127.0.0.1:11434/api/tags >/dev/null
exec uv run jupyter lab notebooks/01_basic_agent.ipynb
