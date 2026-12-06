#!/usr/bin/env bash
# Assistant d'installation Skill Market (Linux / macOS).
# Par défaut : assistant interactif Vercel Labs (`npx skills add`), avec repli possible
# vers le CLI natif `cli/market` (--native ou si Node.js/npx est absent).
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
NATIVE_CLI="$SCRIPT_DIR/../cli/market"

if [ "${1:-}" = "--native" ]; then
  shift
  [ -f "$NATIVE_CLI" ] || { echo "CLI natif introuvable : $NATIVE_CLI" >&2; exit 1; }
  if [ $# -eq 0 ]; then
    exec bash "$NATIVE_CLI" install --pack quality --tool auto
  fi
  exec bash "$NATIVE_CLI" install "$@" --tool auto
fi

if command -v npx >/dev/null 2>&1; then
  exec npx -y skills add BlackAngel242/skill-market "$@"
fi

if [ -f "$NATIVE_CLI" ]; then
  echo "Node.js (npx) absent : bascule vers le CLI natif cli/market (--tool auto)." >&2
  if [ $# -eq 0 ]; then
    exec bash "$NATIVE_CLI" install --pack quality --tool auto
  fi
  exec bash "$NATIVE_CLI" install "$@" --tool auto
fi

echo "Node.js (npx) requis : https://nodejs.org/ — ou installe directement cli/market." >&2
exit 1
