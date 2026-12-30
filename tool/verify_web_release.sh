#!/usr/bin/env bash
# Verify one entire pass against the sealed release. Bound even stalled transfers.
set -euo pipefail

case "$1" in
  dev|app) base="https://$1.lexiconrealms.ir" ;;
  *) echo "Expected dev or app" >&2; exit 2 ;;
esac
files=(release.json sha256sums.txt index.html main.dart.js flutter_bootstrap.js offline.js
       sqlite3.wasm drift_worker.js canvaskit/canvaskit.wasm canvaskit/chromium/canvaskit.wasm vocab_seed.js sfx_bundle.js)
for path in "${files[@]}"; do
  test -s "release/$path"
done

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
deadline=$((SECONDS + 240))
delay=2
for attempt in {1..12}; do
  matched=true
  for path in "${files[@]}"; do
    remaining=$((deadline - SECONDS))
    if (( remaining <= 0 )); then exit 1; fi
    # Pages serves the sealed index at the canonical homepage. Cloudflare
    # redirects /index.html to /; compare / directly rather than accepting redirects.
    route="$path"
    if [[ "$path" == index.html ]]; then route=""; fi
    url="$base/$route?run=$GITHUB_RUN_ID&attempt=$GITHUB_RUN_ATTEMPT&probe=$attempt"
    if status=$(curl --fail --silent --show-error --compressed --connect-timeout 10 \
        --max-time "$((remaining < 60 ? remaining : 60))" -H 'Cache-Control: no-cache' \
        --output "$tmp" --write-out '%{http_code}' "$url") &&
        [[ "$status" == 200 ]] && cmp -s "release/$path" "$tmp"; then
      continue
    fi
    echo "$base/$path is unavailable or differs (HTTP $status, pass $attempt)." >&2
    matched=false
    break
  done
  if [[ "$matched" == true ]] && (( SECONDS < deadline )); then
    echo "Verified all release bytes on $base in pass $attempt."
    exit 0
  fi
  if (( attempt == 12 || SECONDS + delay >= deadline )); then break; fi
  sleep "$delay"
  delay=$((delay < 16 ? delay * 2 : 30))
done
echo "Could not verify the exact candidate on $base within the propagation window." >&2
exit 1
