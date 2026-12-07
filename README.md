# Практика 1 — базовый агент

macOS / bash. Из корня репозитория:

```bash
bash setup.sh
bash start.sh
```

Если Ollama не установлена и Homebrew отсутствует, установите приложение с https://ollama.com/download, запустите его и повторите setup.sh.

Для меньшей модели используйте одинаковую переменную при настройке и запуске:

```bash
OLLAMA_MODEL=qwen3:1.7b bash setup.sh
OLLAMA_MODEL=qwen3:1.7b bash start.sh
```

Проверка API и JSON-ответа на CPU: `uv run python check.py` (для альтернативной модели задайте OLLAMA_MODEL).
В Jupyter выберите Python 3 (ipykernel), затем Restart Kernel and Run All Cells. При проблемах с моделью можно изменить DEMO_MODE на True в первой ячейке и выполнить все ячейки; для запуска без Ollama используйте `uv run jupyter lab`.

Коммитьте uv.lock, который создаётся при первом uv sync. Если pyproject.toml уже существует, объедините зависимости вместо его замены; аналогично объедините .gitignore. Модели Ollama находятся вне репозитория. Скрипт не удаляет файлы.
