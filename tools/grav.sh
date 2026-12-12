#!/usr/bin/env bash
# Installe et lance Grav autour de ce dépôt (qui n'est que le dossier user/).
#
#   tools/grav.sh install        télécharge le cœur de Grav à côté du dépôt (une seule fois)
#   tools/grav.sh serve [port]   lance le site sur http://localhost:8000
#   tools/grav.sh <commande>     exécute une commande dans l'installation, ex. : tools/grav.sh bin/grav clear
#
# Le cœur est installé dans ../<nom-du-depot>-grav/ ; son dossier user/ est un lien vers ce dépôt.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
GRAV="$(dirname "$REPO")/$(basename "$REPO")-grav"
VERSION="$(sed -n 's/^ *version: *//p' "$REPO/config/versions.yaml" | head -1)"

die() { printf '\033[31m%s\033[0m\n' "$*" >&2; exit 1; }

install() {
  [ -e "$GRAV" ] && die "Déjà installé : $GRAV"
  php -r 'exit(version_compare(PHP_VERSION, "8.3", ">=") ? 0 : 1);' 2>/dev/null \
    || die "PHP 8.3 ou plus est requis (macOS : brew install php)."
  [ -n "$VERSION" ] || die "Version de Grav introuvable dans config/versions.yaml"

  local tmp; tmp="$(mktemp -d)"
  echo "Téléchargement de Grav ${VERSION}…"
  curl -fsSL -o "$tmp/grav.zip" "https://getgrav.org/download/core/grav/$VERSION"
  unzip -q "$tmp/grav.zip" -d "$tmp"
  mv "$tmp/grav" "$GRAV"
  rm -rf "$tmp" "$GRAV/user"
  ln -s "$REPO" "$GRAV/user"
  echo "Grav installé dans $GRAV"
  echo "Lancer le site : tools/grav.sh serve"
}

[ $# -gt 0 ] || { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

case "$1" in
  install) install ;;
  serve)
    [ -d "$GRAV/system" ] || die "Grav n'est pas installé : lancer d'abord tools/grav.sh install"
    PORT="${2:-8000}"
    echo "Site : http://localhost:$PORT   Admin : http://localhost:$PORT/admin   (Ctrl+C pour arrêter)"
    cd "$GRAV" && exec php -S "localhost:$PORT" system/router.php ;;
  *)
    [ -d "$GRAV/system" ] || die "Grav n'est pas installé : lancer d'abord tools/grav.sh install"
    cd "$GRAV" && exec "$@" ;;
esac
