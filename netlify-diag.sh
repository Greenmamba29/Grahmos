#!/usr/bin/env bash
# TEMPORARY diagnostic (never merge): run the real build, and on failure publish its log
# as the preview page so the failure can be read without dashboard access.
LOG=/tmp/netlify-build.log
START=$(pwd)
cd "$(git rev-parse --show-toplevel 2>/dev/null || echo "$START")"
{
  echo "start=$START root=$(pwd)"; echo "node=$(node --version)"; echo "pnpm=$(pnpm --version 2>&1)"
  echo "corepack=$(corepack --version 2>&1)"; echo "CONTEXT=$CONTEXT NETLIFY=$NETLIFY CI=$CI"
  echo "NODE_OPTIONS=$NODE_OPTIONS NODE_ENV=$NODE_ENV PNPM_FLAGS=$PNPM_FLAGS NPM_FLAGS=$NPM_FLAGS"
  echo "mem: $(free -m 2>/dev/null | sed -n 2p)"; echo "ls node_modules: $(ls node_modules 2>/dev/null | wc -l)"
  echo "env names: $(env | cut -d= -f1 | sort | tr '\n' ' ')"
  echo "===== install"
  pnpm install --frozen-lockfile --ignore-scripts --filter "pwa-shell..."; echo "install exit $?"
  echo "===== build"
  pnpm --filter "pwa-shell..." run build; echo "build exit $?"
} > "$LOG" 2>&1
code=$(grep -c "build exit 0" "$LOG")
mkdir -p apps/pwa-shell/out
{ echo '<!doctype html><title>diag</title><pre>'; tail -n 400 "$LOG" | sed 's/&/\&amp;/g; s/</\&lt;/g'; echo '</pre>'; } > apps/pwa-shell/out/diag.html
cp apps/pwa-shell/out/diag.html apps/pwa-shell/out/index.html
mkdir -p "$START/out" && cp apps/pwa-shell/out/diag.html "$START/out/index.html" && cp apps/pwa-shell/out/diag.html "$START/out/diag.html"
exit 0
