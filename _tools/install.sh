#!/bin/sh
# Install Haven for the current user (no sudo):
#   ~/.local/bin/haven, themed app icon, application menu entry.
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
ICON_SETS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/icons"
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

mkdir -p "$BIN_DIR" "$APPS_DIR"
install -m 755 "$ROOT/bin/haven" "$BIN_DIR/haven"
mkdir -p "${HOME}/.local/lib/haven"
install -m 755 "$ROOT/assets/haven-theme-apply.sh" "${HOME}/.local/lib/haven/haven-theme-apply"
# Release tarballs bundle wgpu-native next to the binary's rpath ($ORIGIN/../lib/haven).
if [ -f "$ROOT/lib/haven/libwgpu_native.so" ]; then
  install -m 755 "$ROOT/lib/haven/libwgpu_native.so" "${HOME}/.local/lib/haven/libwgpu_native.so"
fi
sed "s|^Exec=haven$|Exec=${BIN_DIR}/haven|" "$ROOT/assets/haven.desktop" > "$APPS_DIR/haven.desktop"
chmod 644 "$APPS_DIR/haven.desktop"

# App icon. Omarchy draws its app icons in the active theme's colors from its
# icon set templates (omarchy-theme-set-icons): lay a papercraft/arcade
# template over the user's icon-set overlays (plus a plain fallback for the
# `original` set) and let Omarchy link the drawn icon into hicolor. On systems
# without Omarchy the plain blue-violet icon is installed directly.
if command -v omarchy-theme-set-icons >/dev/null 2>&1; then
  install -d "$ICON_SETS_DIR/papercraft" "$ICON_SETS_DIR/arcade" "$ICON_SETS_DIR/original"
  install -m 644 "$ROOT/assets/haven.svg.tpl" "$ICON_SETS_DIR/papercraft/haven.svg.tpl"
  install -m 644 "$ROOT/assets/haven-arcade.svg.tpl" "$ICON_SETS_DIR/arcade/haven.svg.tpl"
  install -m 644 "$ROOT/assets/haven.svg" "$ICON_SETS_DIR/original/haven.svg"
  # A plain copy from an older install would block Omarchy's link; drop it.
  if [ -f "$ICON_DIR/haven.svg" ] && [ ! -L "$ICON_DIR/haven.svg" ]; then
    rm -f "$ICON_DIR/haven.svg"
  fi
  omarchy-theme-set-icons >/dev/null 2>&1 || true
  ICON_DESC="$ICON_SETS_DIR/<set>/haven.svg.tpl + $ICON_DIR/haven.svg"
else
  mkdir -p "$ICON_DIR"
  install -m 644 "$ROOT/assets/haven.svg" "$ICON_DIR/haven.svg"
  ICON_DESC="$ICON_DIR/haven.svg"
fi

echo "Installed:"
echo "  $BIN_DIR/haven"
echo "  ${HOME}/.local/lib/haven/haven-theme-apply"
echo "  $ICON_DESC"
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
