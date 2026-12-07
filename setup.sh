#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
MODEL="${OLLAMA_MODEL:-qwen3:4b-instruct}"
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
free_kb=$(df -Pk . | awk 'END {print $4}')
if [ "$free_kb" -lt 31457280 ]; then
  echo 'Внимание: свободно менее 30 ГиБ. Ничего не удаляем автоматически.'
  df -h .
  du -sh "$HOME/.ollama" "$HOME/.cache/uv" "$HOME/Library/Caches/uv" .venv 2>/dev/null || true
fi
if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi
uv python install 3.12
uv sync
if ! command -v ollama >/dev/null; then
  if [ "$(uname -s)" = Darwin ] && command -v brew >/dev/null; then
    brew install ollama
  else
    echo 'Установите Ollama: https://ollama.com/download и повторите bash setup.sh'
    exit 1
  fi
fi
if ! curl -fsS --max-time 3 http://127.0.0.1:11434/api/tags >/dev/null; then
  nohup ollama serve > .ollama.log 2>&1 < /dev/null &
  for i in $(seq 1 30); do
    if curl -fsS --max-time 2 http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then break; fi
    sleep 1
  done
fi
curl -fsS --max-time 5 http://127.0.0.1:11434/api/tags >/dev/null
ollama pull "$MODEL"
uv run python -c 'import sys, jupyterlab, ipykernel; print(sys.version); print("Jupyter OK")'
OLLAMA_MODEL="$MODEL" uv run python check.py
printf '\nГотово. Запуск: bash start.sh\n'
