import json
import os
import time
from urllib.request import Request, urlopen

model = os.getenv('OLLAMA_MODEL', 'qwen3:4b-instruct')
base = 'http://127.0.0.1:11434'
with urlopen(base + '/api/tags', timeout=5) as response:
    models = [m['name'] for m in json.load(response)['models']]
if model not in models:
    raise SystemExit(f'Модель не найдена: ollama pull {model}')
payload = dict(model=model, messages=[dict(role='user', content='Return JSON with key ok and boolean value true.')], stream=False, format='json', think=False, options=dict(temperature=0, num_gpu=0, num_predict=64, num_ctx=4096))
start = time.perf_counter()
with urlopen(Request(base + '/api/chat', data=json.dumps(payload).encode(), headers={'Content-Type':'application/json'}), timeout=180) as response:
    result = json.load(response)
answer = json.loads(result['message']['content'])
if not isinstance(answer, dict) or answer.get('ok') is not True:
    raise SystemExit(f'Неожиданный ответ модели: {answer!r}')
print(f'LLM OK: {model}; {time.perf_counter()-start:.1f} с')
