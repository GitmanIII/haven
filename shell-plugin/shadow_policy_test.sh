#!/bin/bash

# Tests for shell-plugin/background/shadow-policy.sh using a scratch directory.
# Run: bash shell-plugin/shadow_policy_test.sh

set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
SCRIPT="$ROOT/background/shadow-policy.sh"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/haven-shadow-test.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

pass=0
ok() {
  pass=$((pass + 1))
}

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

expect_eq() {
  local got=$1 want=$2 what=$3
  [ "$got" = "$want" ] || fail "$what: expected '$want', got '$got'"
  ok
}

# A fake Omarchy state: current/background symlink plus a theme background
# still with sibling intro/loop videos, and a Haven-style plain still.
setup() {
  CASE="$WORK/case-$1"
  mkdir -p "$CASE/current/theme/backgrounds/intros" "$CASE/current/theme/backgrounds/loops" "$CASE/haven" "$CASE/shadow"
  printf 'theme-still' >"$CASE/current/theme/backgrounds/0-dot-hands.webp"
  printf 'intro' >"$CASE/current/theme/backgrounds/intros/0-dot-hands.mp4"
  printf 'loop' >"$CASE/current/theme/backgrounds/loops/0-dot-hands.mp4"
  printf 'haven-wall' >"$CASE/haven/e8p8jw.jpg"
  LINK="$CASE/current/background"
  SHADOW="$CASE/shadow"
  STATE="$CASE/background-shadow"
  ORIGIN="$CASE/current/theme/backgrounds/0-dot-hands.webp"
}

policy() {
  bash "$SCRIPT" "$LINK" "$SHADOW" "$STATE" "$1"
}

# 1. Animated theme still + assignments -> static copy linked, origin recorded.
setup 1
ln -nsf "$ORIGIN" "$LINK"
expect_eq "$(policy 1)" "shadow" "animated still with assignments shadows"
expect_eq "$(readlink "$LINK")" "$SHADOW/0-dot-hands.webp" "link points at the shadow copy"
expect_eq "$(cat "$SHADOW/0-dot-hands.webp")" "theme-still" "copy holds the still bytes"
expect_eq "$(cat "$STATE")" "$ORIGIN" "origin recorded"
# Idempotent: running again changes nothing and still reports shadow.
s1=$(policy 1)
expect_eq "$s1" "shadow" "second pass stays shadowed"
expect_eq "$(readlink "$LINK")" "$SHADOW/0-dot-hands.webp" "link unchanged on second pass"

# 2. Clearing the last assignment restores the original animated still.
expect_eq "$(policy 0)" "restored" "clearing assignments restores the link"
expect_eq "$(readlink "$LINK")" "$ORIGIN" "link back at the theme background"
[ ! -e "$SHADOW/0-dot-hands.webp" ] || fail "shadow copy not removed"
[ ! -e "$STATE" ] || fail "state file not removed"
ok

# 3. Non-animated still with assignments: nothing to shadow.
setup 3
ln -nsf "$CASE/haven/e8p8jw.jpg" "$LINK"
expect_eq "$(policy 1)" "still" "plain still needs no shadow"
expect_eq "$(readlink "$LINK")" "$CASE/haven/e8p8jw.jpg" "link untouched"
[ ! -e "$STATE" ] || fail "no state file for plain still"
ok

# 4. Origin stops being animated while shadowed -> hand it back.
setup 4
ln -nsf "$ORIGIN" "$LINK"
expect_eq "$(policy 1)" "shadow" "setup shadow for cleared case"
rm -f "$CASE/current/theme/backgrounds/intros/0-dot-hands.mp4" "$CASE/current/theme/backgrounds/loops/0-dot-hands.mp4"
expect_eq "$(policy 1)" "cleared" "non-animated origin returns to the link"
expect_eq "$(readlink "$LINK")" "$ORIGIN" "link back at origin"
[ ! -e "$STATE" ] || fail "state file cleaned on cleared"
ok

# 5. Switching to a different animated background re-shadows and drops the old copy.
setup 5
ln -nsf "$ORIGIN" "$LINK"
expect_eq "$(policy 1)" "shadow" "shadow first background"
printf 'second-still' >"$CASE/current/theme/backgrounds/1-other.webp"
printf 'loop' >"$CASE/current/theme/backgrounds/loops/1-other.mp4"
ln -nsf "$CASE/current/theme/backgrounds/1-other.webp" "$LINK"
expect_eq "$(policy 1)" "shadow" "shadow second background"
expect_eq "$(readlink "$LINK")" "$SHADOW/1-other.webp" "link at new shadow copy"
expect_eq "$(cat "$STATE")" "$CASE/current/theme/backgrounds/1-other.webp" "origin updated"
[ ! -e "$SHADOW/0-dot-hands.webp" ] || fail "stale shadow copy removed"
ok

# 6. Origin disappeared while shadowed and assignments cleared: keep the copy.
setup 6
ln -nsf "$ORIGIN" "$LINK"
expect_eq "$(policy 1)" "shadow" "setup shadow for orphan case"
rm -f "$ORIGIN"
expect_eq "$(policy 0)" "orphan" "missing origin leaves the copy linked"
expect_eq "$(readlink "$LINK")" "$SHADOW/0-dot-hands.webp" "link stays on the still copy"
[ -e "$SHADOW/0-dot-hands.webp" ] || fail "orphan copy kept"
[ ! -e "$STATE" ] || fail "orphan state file removed"
ok

# 7. No assignments and no shadow: nothing to do.
setup 7
ln -nsf "$ORIGIN" "$LINK"
expect_eq "$(policy 0)" "none" "plain link with no assignments is untouched"
expect_eq "$(readlink "$LINK")" "$ORIGIN" "link untouched"
ok

# 8. Origin content changed: the copy refreshes in place.
setup 8
ln -nsf "$ORIGIN" "$LINK"
expect_eq "$(policy 1)" "shadow" "setup shadow for refresh case"
printf 'theme-still-v2' >"$ORIGIN"
expect_eq "$(policy 1)" "shadow" "refresh pass"
expect_eq "$(cat "$SHADOW/0-dot-hands.webp")" "theme-still-v2" "copy refreshed from origin"
ok

# 9. Intro-only background (no loops/) is still animated.
setup 9
rm -rf "$CASE/current/theme/backgrounds/loops"
ln -nsf "$ORIGIN" "$LINK"
expect_eq "$(policy 1)" "shadow" "intro-only still is shadowed"
ok

echo "ok shadow policy: $pass assertions"
