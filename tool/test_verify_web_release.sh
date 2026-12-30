#!/usr/bin/env bash
# Offline regression for HTTP 200 responses during edge propagation.
set -euo pipefail
verify="$(cd "$(dirname "$0")" && pwd)/verify_web_release.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
mkdir -p release/canvaskit/chromium bin
for path in release.json sha256sums.txt index.html main.dart.js flutter_bootstrap.js offline.js \
            sqlite3.wasm drift_worker.js canvaskit/canvaskit.wasm canvaskit/chromium/canvaskit.wasm vocab_seed.js sfx_bundle.js; do
  echo "approved $path" > "release/$path"
done
cat > bin/curl <<'CURL'
#!/usr/bin/env bash
set -eu
while [[ "$1" != --output ]]; do shift; done
target=$2
url=${!#}
echo "$url" >> requests
path=${url#https://*.lexiconrealms.ir/}
path=${path%%\?*}
if [[ "$path" == "$STALE" && ( "$url" == *'&probe=1' || "$STUCK" == yes ) ]]; then
  echo stale > "$target"
else
  cp "release/$path" "$target"
fi
printf 200
CURL
printf '#!/bin/sh\necho "$1" >> delays\n' > bin/sleep
chmod +x bin/*
export PATH="$tmp/bin:$PATH" GITHUB_RUN_ID=123 GITHUB_RUN_ATTEMPT=2
STALE=release.json STUCK=no bash "$verify" app
grep -Fxq 'https://app.lexiconrealms.ir/release.json?run=123&attempt=2&probe=2' requests
STALE=main.dart.js STUCK=no bash "$verify" dev
test "$(grep -c '/index.html?' requests)" = 3
if STALE=sha256sums.txt STUCK=yes bash "$verify" app; then
  echo 'Persistent mismatch was accepted' >&2
  exit 1
fi
test "$(grep -c 'app.lexiconrealms.ir/sha256sums.txt?' requests)" = 13
test "$(tail -1 delays)" = 30
echo 'Stale manifests and late assets recovered. Persistent HTTP 200 mismatch rejected.'
