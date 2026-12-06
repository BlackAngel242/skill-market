#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

export HOME="$tmp/profile"
export MARKET_HOME="$tmp/market"
mkdir -p "$HOME" "$MARKET_HOME"

# 1. Alias clients modernes (antigravity, agy, opencode) -> .agents/skills
mkdir -p "$HOME/.agents/skills/demo-alias"
printf '%s\n' '{"name":"demo-alias","version":"1.0.0","installed_at":"2026-12-06"}' > "$HOME/.agents/skills/demo-alias/installed.json"
for alias in antigravity agy opencode; do
  bash "$root/cli/market" installed --tool "$alias" | grep -q 'demo-alias 1.0.0'
done

# 2. --tool auto detecte .agents/skills puis bascule sur .claude/skills si .agents absent
bash "$root/cli/market" installed --tool auto | grep -q 'demo-alias 1.0.0'
rm -rf "$HOME/.agents"
mkdir -p "$HOME/.claude/skills/demo-claude"
printf '%s\n' '{"name":"demo-claude","version":"1.0.0","installed_at":"2026-12-06"}' > "$HOME/.claude/skills/demo-claude/installed.json"
bash "$root/cli/market" installed --tool auto | grep -q 'demo-claude 1.0.0'

# 3. Mock curl pour tester packs, --pack inconnu, doctor --all-clients sans reseau
mkdir -p "$tmp/bin"
cat > "$tmp/bin/curl" <<'EOF'
#!/bin/sh
printf '%s\n' '{"skills":[{"name":"demo-claude","version":"1.0.0","path":"skills/demo-claude"}],"packs":{"quality":{"description":"PRD + QA","skills":["prd-table-ronde","fixit"]}}}'
EOF
chmod +x "$tmp/bin/curl"

PATH="$tmp/bin:$PATH" bash "$root/cli/market" packs | grep -q 'quality (prd-table-ronde, fixit)'
if PATH="$tmp/bin:$PATH" bash "$root/cli/market" install --pack inexistant 2>/dev/null; then
  echo 'KO: pack inexistant accepté' >&2; exit 1
fi

# 4. doctor --all-clients detecte un skill non suivi dans .agents/skills
mkdir -p "$HOME/.agents/skills/npx-skill"
printf '%s\n' '{"name":"npx-skill","version":"1.0.0","requires":{"bins":[]}}' > "$HOME/.agents/skills/npx-skill/skill.json"
set +e
doc_out=$(PATH="$tmp/bin:$PATH" bash "$root/cli/market" doctor --all-clients 2>&1)
doc_rc=$?
set -e
[ "$doc_rc" -eq 1 ] || { echo "KO: doctor --all-clients rc=$doc_rc" >&2; exit 1; }
printf '%s' "$doc_out" | grep -q 'npx-skill : non suivi'

# 5. clean-backups --keep 2 garde les 2 plus recents par skill
mkdir -p "$MARKET_HOME/backup/fixit-2.0.0-20261101010101-1" \
         "$MARKET_HOME/backup/fixit-2.1.0-20261102010101-2" \
         "$MARKET_HOME/backup/fixit-2.2.0-20261103010101-3" \
         "$MARKET_HOME/backup/fixit-2.3.0-20261104010101-4"
touch -t 202611010101 "$MARKET_HOME/backup/fixit-2.0.0-20261101010101-1"
touch -t 202611020101 "$MARKET_HOME/backup/fixit-2.1.0-20261102010101-2"
touch -t 202611030101 "$MARKET_HOME/backup/fixit-2.2.0-20261103010101-3"
touch -t 202611040101 "$MARKET_HOME/backup/fixit-2.3.0-20261104010101-4"
clean_out=$(bash "$root/cli/market" clean-backups --keep 2)
printf '%s' "$clean_out" | grep -q 'Sauvegardes supprimées : 2'
count_left=$(find "$MARKET_HOME/backup" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
[ "$count_left" = "2" ] || { echo "KO: $count_left sauvegardes restantes au lieu de 2" >&2; exit 1; }

# 6. Syntaxe install-linux-macos.sh
bash -n "$root/scripts/install-linux-macos.sh"

echo 'OK: v2 CLI Bash (alias, auto-detect, packs, doctor --all-clients, clean-backups, install-linux-macos.sh).'
