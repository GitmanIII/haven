#!/bin/sh
# Validate and install Haven's Quickshell background plugin.
#
#   _tools/install-plugin.sh           validate + copy to ~/.config/omarchy/plugins/haven.wallpaper
#   _tools/install-plugin.sh --enable  also rescan and enable it in the running shell
#
# Without --enable this never touches the running Omarchy shell. Enabling
# haven.wallpaper replaces omarchy.background as the active background service
# (and is what makes per-display assignments live).
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$(readlink -f "$0" 2>/dev/null || echo "$0")")/.." && pwd)
SRC="$ROOT/shell-plugin/background"
PLUGINS_DIR="${HOME}/.config/omarchy/plugins"
DEST="${PLUGINS_DIR}/haven.wallpaper"
SHELL_DIR="${OMARCHY_PATH:-/usr/share/omarchy}/shell"
ENABLE=0

usage() {
  cat <<'EOF'
Usage: _tools/install-plugin.sh [--enable]

Validates shell-plugin/background (manifest + qmllint) and copies it to
~/.config/omarchy/plugins/haven.wallpaper. With --enable, also runs
`omarchy-shell shell rescanPlugins` and `omarchy plugin enable haven.wallpaper`.
Without --enable the running shell is left untouched.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --enable) ENABLE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "install-plugin: unknown argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

[ -f "$SRC/manifest.json" ] && [ -f "$SRC/Background.qml" ] || {
  echo "install-plugin: missing $SRC/manifest.json or Background.qml" >&2
  exit 1
}
command -v omarchy >/dev/null 2>&1 || {
  echo "install-plugin: omarchy is not on PATH" >&2
  exit 1
}

echo "Validating plugin manifest..."
omarchy plugin validate "$SRC"

QMLLINT=$(command -v qmllint 2>/dev/null || true)
if [ -z "$QMLLINT" ] && [ -x /usr/lib/qt6/bin/qmllint ]; then
  QMLLINT=/usr/lib/qt6/bin/qmllint
fi
[ -n "$QMLLINT" ] || {
  echo "install-plugin: qmllint not found" >&2
  exit 1
}
[ -d "$SHELL_DIR" ] || {
  echo "install-plugin: Omarchy shell sources not found at $SHELL_DIR" >&2
  exit 1
}

# qs.Commons / qs.Ui are imported as qs.* while their qmldir lives in
# $SHELL_DIR/{Commons,Ui}; expose that layout under a temporary import root so
# qmllint resolves the same modules the running shell does.
IMPORT_DIR=$(mktemp -d "${TMPDIR:-/tmp}/haven-qmlimport.XXXXXX")
STAGE=""
cleanup() {
  rm -rf "$IMPORT_DIR"
  if [ -n "$STAGE" ] && [ -d "$STAGE" ]; then
    rm -rf "$STAGE"
  fi
}
trap cleanup EXIT INT TERM

ln -s "$SHELL_DIR" "$IMPORT_DIR/qs"
echo "Linting Background.qml..."
(cd "$ROOT" && "$QMLLINT" -I "$IMPORT_DIR" shell-plugin/background/Background.qml)

mkdir -p "$PLUGINS_DIR"
STAGE=$(mktemp -d "${PLUGINS_DIR}/.haven.wallpaper.XXXXXX")
cp -R "$SRC/." "$STAGE/"
rm -rf "$DEST"
mv "$STAGE" "$DEST"
STAGE=""
echo "Installed plugin to $DEST"

if [ "$ENABLE" -eq 0 ]; then
  echo "Running shell was not touched. Enable later with: $0 --enable"
  echo "(or: omarchy-shell shell rescanPlugins && omarchy plugin enable haven.wallpaper)"
  exit 0
fi

command -v omarchy-shell >/dev/null 2>&1 || {
  echo "install-plugin: omarchy-shell not found; cannot enable" >&2
  exit 1
}
omarchy-shell shell rescanPlugins >/dev/null
# Disable other third-party background services cloned from omarchy.background
# (for example aether.background or an older Haven id): only one service should
# own the "background" IPC target.
if command -v jq >/dev/null 2>&1; then
  for other in $(omarchy plugin list --json 2>/dev/null | jq -r --arg keep "haven.wallpaper" '
      .[] | select(.enabled == true and .id != $keep
                   and ((.kinds // []) | index("service")) != null
                   and ((.clonedFrom // "") == "omarchy.background"))
          | .id' 2>/dev/null); do
    omarchy plugin disable "$other" >/dev/null 2>&1 || true
  done
fi
omarchy plugin enable haven.wallpaper
# Enabling a third-party background service normally disables the stock one;
# if it stayed on, switch it off so the "background" target has one owner.
if omarchy plugin list 2>/dev/null | grep -qE '^omarchy\.background[[:space:]]+enabled'; then
  omarchy plugin disable omarchy.background >/dev/null 2>&1 || true
fi
# A full plugin reload unloads non-keepLoaded services and clears Quickshell's
# component cache, so the fresh service instance is the only handler for the
# "background" target (no stale instances from earlier experiments/clones).
omarchy-shell shell reloadPlugins >/dev/null 2>&1 || true
sleep 1
echo "Enabled haven.wallpaper (rescan complete)."
