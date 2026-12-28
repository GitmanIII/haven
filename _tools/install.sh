#!/bin/sh
# Install Haven for the current user (no sudo):
#   ~/.local/bin/haven, hicolor icon, application menu entry.
# Optional: --plugin also installs the per-display Quickshell background
# plugin; add --enable to switch the live Omarchy shell over to it.
#
#   _tools/install.sh                 app only
#   _tools/install.sh --plugin        app + plugin files (shell untouched)
#   _tools/install.sh --plugin --enable   app + plugin, enabled live
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BIN_DIR="${HOME}/.local/bin"
ICON_DIR="${HOME}/.local/share/icons/hicolor/scalable/apps"
APPS_DIR="${HOME}/.local/share/applications"
WITH_PLUGIN=0
ENABLE=0

for arg in "$@"; do
  case "$arg" in
    --plugin) WITH_PLUGIN=1 ;;
    --enable) ENABLE=1; WITH_PLUGIN=1 ;;
    -h|--help)
      sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "install: unknown argument: $arg" >&2; exit 2 ;;
  esac
done

if [ ! -x "$ROOT/bin/haven" ]; then
  echo "Building bin/haven..."
  "$ROOT/_tools/build.sh"
fi

mkdir -p "$BIN_DIR" "$ICON_DIR" "$APPS_DIR"
install -m 755 "$ROOT/bin/haven" "$BIN_DIR/haven"
install -m 644 "$ROOT/assets/haven.svg" "$ICON_DIR/haven.svg"
mkdir -p "${HOME}/.local/lib/haven"
install -m 755 "$ROOT/assets/haven-theme-apply.sh" "${HOME}/.local/lib/haven/haven-theme-apply"
sed "s|^Exec=haven$|Exec=${BIN_DIR}/haven|" "$ROOT/assets/haven.desktop" > "$APPS_DIR/haven.desktop"
chmod 644 "$APPS_DIR/haven.desktop"
echo "Installed:"
echo "  $BIN_DIR/haven"
echo "  ${HOME}/.local/lib/haven/haven-theme-apply"
echo "  $ICON_DIR/haven.svg"
echo "  $APPS_DIR/haven.desktop"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Note: $BIN_DIR is not on PATH in this shell; the menu entry uses the absolute path." ;;
esac

if [ "$WITH_PLUGIN" -eq 1 ]; then
  if [ "$ENABLE" -eq 1 ]; then
    "$ROOT/_tools/install-plugin.sh" --enable
  else
    "$ROOT/_tools/install-plugin.sh"
  fi
fi
