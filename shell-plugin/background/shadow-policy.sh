#!/bin/bash

# Keep Omarchy's global background link compatible with Haven's per-display
# wallpaper assignments.
#
# Omarchy plays a theme's animated background (intro and loop videos) through
# OWE whenever the link resolves to a still that has sibling `intros/` or
# `loops/` videos. While OWE plays a video it suspends the shell background
# service, which hides Haven's per-display panels and covers every screen with
# the theme video. To stop that, while any per-display assignment exists the
# link is pointed at a still copy of the same background under
# ~/.local/state/haven/background/ (a directory without sibling videos), so
# OWE treats the background as a plain still and leaves it to the shell. The
# original target is recorded in ~/.local/state/haven/background-shadow and the
# link is put back as soon as the last assignment is cleared.
#
# Usage: shadow-policy.sh <background-link> <shadow-dir> <state-file> <has-assignments 1|0>
# Prints one word: shadow | keep | cleared | still | restored | orphan | none

set -u

link=${1:-}
shadow_dir=${2:-}
state_file=${3:-}
have=${4:-0}

is_image() {
  case ${1,,} in
    *.jpg | *.jpeg | *.png | *.bmp | *.webp) return 0 ;;
  esac
  return 1
}

# True when Omarchy's animated background machinery would play a video for
# this still: a matching intro or loop video sits beside it. This mirrors
# omarchy-theme-bg-boot-intro's resolve_intro() and OWE's loop lookup.
is_animated() {
  local p=$1 d s e
  is_image "$p" || return 1
  [ -f "$p" ] || return 1
  d=${p%/*}
  s=${p##*/}
  s=${s%.*}
  for e in mp4 m4v mov webm mkv avi; do
    if [ -f "$d/intros/$s.$e" ] || [ -f "$d/loops/$s.$e" ]; then
      return 0
    fi
  done
  return 1
}

is_shadow_path() {
  case $1 in
    "$shadow_dir"/*) return 0 ;;
  esac
  return 1
}

clean_shadow() {
  if [ -d "$shadow_dir" ]; then
    find "$shadow_dir" -maxdepth 1 -type f -delete 2>/dev/null || true
  fi
  rm -f -- "$state_file" 2>/dev/null || true
}

link_target=$(readlink -f -- "$link" 2>/dev/null || true)
origin=""
if [ -f "$state_file" ]; then
  origin=$(head -n 1 -- "$state_file" 2>/dev/null || true)
fi

if [ "$have" = "1" ]; then
  if is_shadow_path "$link_target"; then
    # Already a static copy: keep the copy current with its origin and hand
    # the link back if the origin itself stopped being animated.
    if [ -n "$origin" ] && [ -f "$origin" ] && is_image "$origin"; then
      copy="$shadow_dir/${origin##*/}"
      if [ "$copy" != "$link_target" ] || ! cmp -s -- "$origin" "$copy" 2>/dev/null; then
        mkdir -p "$shadow_dir" || exit 1
        cp -f -- "$origin" "$copy" || exit 1
      fi
      if is_animated "$origin"; then
        if [ "$link_target" != "$copy" ]; then
          ln -nsf -- "$copy" "$link" || exit 1
        fi
        echo shadow
      else
        ln -nsf -- "$origin" "$link" || exit 1
        clean_shadow
        echo cleared
      fi
    else
      echo keep
    fi
  elif is_animated "$link_target"; then
    mkdir -p "$shadow_dir" || exit 1
    copy="$shadow_dir/${link_target##*/}"
    if [ ! -f "$copy" ] || ! cmp -s -- "$link_target" "$copy" 2>/dev/null; then
      cp -f -- "$link_target" "$copy" || exit 1
    fi
    printf '%s\n' "$link_target" >"$state_file" || exit 1
    find "$shadow_dir" -maxdepth 1 -type f ! -name "${link_target##*/}" -delete 2>/dev/null || true
    ln -nsf -- "$copy" "$link" || exit 1
    echo shadow
  else
    if [ -f "$state_file" ]; then
      clean_shadow
    fi
    echo still
  fi
else
  if is_shadow_path "$link_target"; then
    if [ -n "$origin" ] && [ -f "$origin" ]; then
      ln -nsf -- "$origin" "$link" || exit 1
      clean_shadow
      echo restored
    else
      # The origin is gone; the copy is still a valid still, so leave the link
      # alone and only forget the shadow bookkeeping.
      rm -f -- "$state_file" 2>/dev/null || true
      echo orphan
    fi
  else
    if [ -f "$state_file" ]; then
      clean_shadow
    fi
    echo none
  fi
fi
