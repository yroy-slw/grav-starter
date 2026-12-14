#!/usr/bin/env bash
# Vérification rapide après une mise à jour de Grav ou des plugins.
# Usage (depuis la racine du dépôt) :
#   tools/check.sh                       # http://localhost:8000
#   tools/check.sh http://localhost:8001
#
# Pages testées : liste par défaut ci-dessous, ou une par ligne dans tools/check-urls.txt
# (format : "<chemin> <code HTTP attendu> [texte qui doit apparaître]").

set -u
BASE="${1:-http://localhost:8000}"
USER_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$(dirname "$USER_DIR")"
# Installation faite par tools/grav.sh : le cœur est à côté du dépôt
[ -d "$ROOT/system" ] || ROOT="$ROOT/$(basename "$USER_DIR")-grav"
URLS_FILE="$USER_DIR/tools/check-urls.txt"
LOG="$ROOT/logs/grav.log"

DEFAULT_URLS='/ 200 class="grav-nav"
/en 200 class="grav-nav"
/equipe 200 class="grav-team"
/en/team 200 class="grav-team"
/domaines 200 class="grav-cards"
/contact 200 name="contact"
/en/contact 200 name="contact"
/sitemap.xml 200 <urlset
/options 404
/menus 404
/page-qui-n-existe-pas 404
/admin 200'

# Textes qui ne doivent jamais apparaître dans une page
ERRORS='Whoops|Fatal error|Twig\\Error|Twig_Error|Uncaught|Stack trace|Warning:</b>|Deprecated:</b>'

red() { printf '\033[31m%s\033[0m\n' "$1"; }
green() { printf '\033[32m%s\033[0m\n' "$1"; }

if [ -f "$URLS_FILE" ]; then URLS="$(grep -v '^\s*#' "$URLS_FILE" | grep -v '^\s*$')"; else URLS="$DEFAULT_URLS"; fi

if ! curl -s -o /dev/null --max-time 5 "$BASE/"; then
  red "Serveur injoignable sur $BASE (lancé avec : php -S localhost:8000 system/router.php ?)"
  exit 2
fi

# Le site redirige tout vers /admin tant qu'aucun compte administrateur n'existe
if [ "$(curl -s -o /dev/null -w '%{redirect_url}' "$BASE/")" = "$BASE/admin" ]; then
  red "Aucun compte admin : le site redirige vers /admin. Crée le compte puis relance."
  exit 2
fi

LOG_LINES_BEFORE=$( [ -f "$LOG" ] && wc -l < "$LOG" || echo 0 )
FAIL=0
TMP="$(mktemp)"

while read -r path expected needle; do
  [ -z "$path" ] && continue
  code=$(curl -s -o "$TMP" -w '%{http_code}' --max-time 15 "$BASE$path")
  problem=""
  [ "$code" != "$expected" ] && problem="code $code au lieu de $expected"
  if [ -z "$problem" ] && [ -n "${needle:-}" ] && ! grep -qF "$needle" "$TMP"; then problem="texte « $needle » absent"; fi
  if [ -z "$problem" ] && grep -qE "$ERRORS" "$TMP"; then problem="message d'erreur PHP/Twig dans la page"; fi
  if [ -n "$problem" ]; then red "✗ $path : $problem"; FAIL=1; else green "✓ $path"; fi
done <<< "$URLS"
rm -f "$TMP"

# Nouvelles erreurs dans logs/grav.log pendant le test
if [ -f "$LOG" ]; then
  NEW_ERRORS=$(tail -n +"$((LOG_LINES_BEFORE + 1))" "$LOG" | grep -E 'grav\.(ERROR|CRITICAL|ALERT|EMERGENCY)' || true)
  if [ -n "$NEW_ERRORS" ]; then red "✗ Erreurs dans logs/grav.log :"; echo "$NEW_ERRORS" | tail -5; FAIL=1; fi
fi

if [ "$FAIL" = 0 ]; then green "Tout est OK ($BASE)"; else red "Au moins un problème : ne pas déployer."; fi
exit "$FAIL"
