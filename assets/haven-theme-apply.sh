#!/bin/bash

# Apply a Haven-generated colors.toml as a palette overlay on the currently
# selected Omarchy theme.
#
# Haven owns the palette (one folder per theme under
# ~/.config/haven/themes/<id>/) and never creates or edits a theme in
# ~/.config/omarchy/themes or /usr/share/omarchy/themes. The active Omarchy theme name, background link, and theme
# picker entries stay untouched; only the generated runtime theme files and
# app colors are updated. Selecting any Omarchy theme (or `omarchy theme
# refresh`) rebuilds the runtime theme from its source and clears the overlay.
#
# Usage: haven-theme-apply <colors.toml>

set -euo pipefail

COLORS_SOURCE="${1:-}"
if [[ -z $COLORS_SOURCE || ! -f $COLORS_SOURCE ]]; then
  echo "usage: haven-theme-apply <colors.toml>" >&2
  exit 2
fi

CURRENT="$HOME/.local/state/omarchy/current"
THEME_PATH="$CURRENT/theme"
THEME_NAME_PATH="$CURRENT/theme.name"
NEXT="$CURRENT/next-theme"
THEME_GENERATION_PATH="$CURRENT/theme.generation"
THEME_SET_LOCK="${XDG_RUNTIME_DIR:-/tmp}/omarchy-theme-set.lock"
THEME_RETINT_LOCK="${XDG_RUNTIME_DIR:-/tmp}/omarchy-theme-set-retint.lock"
OMARCHY_PATH="${OMARCHY_PATH:-/usr/share/omarchy}"
export OMARCHY_PATH

if [[ ! -d $THEME_PATH || ! -f $THEME_NAME_PATH ]]; then
  echo "No active Omarchy theme found — set an Omarchy theme first." >&2
  exit 1
fi

THEME_NAME=$(cat "$THEME_NAME_PATH")
case "$THEME_NAME" in
  ""|.*|*/*)
    echo "The active Omarchy theme name is invalid." >&2
    exit 1
    ;;
esac

mkdir -p "$CURRENT"
exec 9>"$THEME_SET_LOCK"
flock 9

rm -rf "$NEXT"
mkdir -p "$NEXT"

# Stage the active theme from its sources in the same order as
# omarchy-theme-set: official theme, packaged backgrounds, then user overlay.
OFFICIAL="$OMARCHY_PATH/themes/$THEME_NAME"
USER_THEME="$HOME/.config/omarchy/themes/$THEME_NAME"
PACKAGED="${OMARCHY_PACKAGED_THEMES_PATH:-/usr/share/omarchy/themes}/$THEME_NAME/backgrounds"

if [[ -d $OFFICIAL ]]; then
  cp -a "$OFFICIAL/." "$NEXT/"
fi
if [[ -d $PACKAGED ]]; then
  mkdir -p "$NEXT/backgrounds"
  cp -a --update=none "$PACKAGED/." "$NEXT/backgrounds/" 2>/dev/null || true
fi
if [[ -d $USER_THEME ]]; then
  cp -a "$USER_THEME/." "$NEXT/"
fi

if [[ -z $(find "$NEXT" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null) ]]; then
  rm -rf "$NEXT"
  echo "Theme '$THEME_NAME' has no source files to build from." >&2
  exit 1
fi

# Keep the active background target valid if it lives inside the runtime
# theme directory, since the swap below replaces that directory.
bg_target=$(readlink -f "$CURRENT/background" 2>/dev/null || true)
if [[ -n $bg_target && -f $bg_target && $bg_target == "$THEME_PATH/"* ]]; then
  rel=${bg_target#"$THEME_PATH/"}
  mkdir -p "$NEXT/$(dirname "$rel")"
  cp -f "$bg_target" "$NEXT/$rel"
fi

# Put Haven's palette on top and render Omarchy's templates from it.
cp -f "$COLORS_SOURCE" "$NEXT/colors.toml"
omarchy-theme-set-templates

# Swap the runtime theme and bump Omarchy's generation token so any older
# deferred retint batches are superseded.
rm -rf "$THEME_PATH"
mv "$NEXT" "$THEME_PATH"
GENERATION="$$-${EPOCHREALTIME//[!0-9]/}"
printf '%s\n' "$GENERATION" >"$THEME_GENERATION_PATH" 2>/dev/null || true

shell_ipc() {
  timeout 2 omarchy-shell "$@" >/dev/null 2>&1
}

colors_payload=$(base64 -w 0 "$THEME_PATH/colors.toml" 2>/dev/null || true)
shell_payload=$([[ -f $THEME_PATH/shell.toml ]] && base64 -w 0 "$THEME_PATH/shell.toml" || true)
shell_ipc shell applyTheme "$colors_payload" "$shell_payload" || true

# Omarchy's retint helpers take the theme lock themselves; release it once the
# runtime theme and shell payload are in place so they cannot deadlock.
flock -u 9
exec 9>&-

# Refresh background panels so per-display assignments re-probe/reload after
# the runtime theme replacement.
shell_ipc background refresh || true

run_parallel() {
  local command index
  local -a commands=("$@") pids=()
  for command in "${commands[@]}"; do
    command -v "$command" >/dev/null 2>&1 || continue
    "$command" </dev/null >/dev/null 2>&1 &
    pids+=("$!")
  done
  for index in "${!pids[@]}"; do
    wait "${pids[$index]}" 2>/dev/null || true
  done
}

visible_theme_commands=(
  omarchy-theme-set-icons
  omarchy-restart-terminal
  omarchy-theme-set-foot
  omarchy-theme-set-tmux
  omarchy-restart-btop
  omarchy-restart-opencode
  omarchy-restart-helix
  omarchy-theme-set-hunk
  omarchy-restart-hyprctl
)

other_theme_commands=(
  omarchy-theme-set-gnome
  omarchy-theme-set-qt
  omarchy-theme-set-pi
  omarchy-theme-set-claude
  omarchy-theme-set-hermes
  omarchy-theme-set-t3code
  omarchy-theme-set-herdr-app
  omarchy-theme-set-browser
  omarchy-theme-set-splash
  omarchy-theme-set-vscode
  omarchy-theme-set-obsidian
  omarchy-theme-set-keyboard
  omarchy-theme-set-fcitx5
)

run_parallel "${visible_theme_commands[@]}"

# Retint apps that only read their configs on next launch after the on-screen
# apps, unless a newer theme switch replaced this palette in the meantime.
(
  exec 8>"$THEME_RETINT_LOCK"
  flock 8
  if [[ $(<"$THEME_GENERATION_PATH") == "$GENERATION" ]]; then
    run_parallel "${other_theme_commands[@]}"
  fi
) </dev/null >/dev/null 2>&1 &
