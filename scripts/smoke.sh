#!/usr/bin/env bash
set -euo pipefail

# Run inside the container network namespace, without publishing a host port.
container=$(docker run --detach --network none -e DB_SECRET='{}' "$1")
trap 'docker rm -fv "$container" >/dev/null' EXIT
for attempt in {1..20}; do
  if docker exec "$container" python -c '
import json
from urllib.request import urlopen
with urlopen("http://127.0.0.1:8080/health", timeout=2) as response:
    assert response.status == 200 and json.load(response)["status"] == "ok"
' 2>/dev/null; then
    echo "Gunicorn health check passed on attempt $attempt"
    exit 0
  fi
  sleep 1
done
echo "Health check failed after 20 attempts" >&2
docker logs --tail 40 "$container" >&2
exit 1
