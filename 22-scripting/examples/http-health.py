"""Local-only synthetic health check."""
import json
from urllib.request import urlopen
from urllib.error import URLError

url = "http://127.0.0.1:8000/"
try:
    with urlopen(url, timeout=5) as response:
        print(json.dumps({"status": response.status}))
        if response.status != 200:
            raise SystemExit(1)
except (URLError, TimeoutError) as exc:
    print(json.dumps({"error": type(exc).__name__}))
    raise SystemExit(1)
