#!/bin/sh
# Screenshot the running Haven window:
#   _tools/look.sh OUT.png [AFTER_SECONDS] [KEYS]
# Extra env for the app (e.g. HAVEN_TARGET=2, HAVEN_THEME_SOURCE=2) via LOOK_ENV.
# Uses Omarchy's app screenshotter (floating window, never touches the real
# desktop). Concurrent invocations serialize on a lock so windows never clash.
set -e
cd "$(dirname "$0")/.."
out="${1:-shots/look.png}"
after="${2:-3}"
keys="${3:-}"
size="${HAVEN_LOOK_SIZE:-1440x900}"
[ -x bin/haven ] || _tools/build.sh
mkdir -p "$(dirname "$out")"
exec 9>/tmp/opencode/haven-look.lock
flock 9
lib="${HOME}/.local/wgpu-native/lib"
run_env="LD_LIBRARY_PATH=${lib}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} HAVEN_THEME_HELPER=$PWD/assets/haven-theme-apply.sh ${LOOK_ENV:-}"
if [ -n "$keys" ]; then
  omarchy agent look app --size "$size" --keys "$keys" --after "$after" --out "$out" -- \
    env $run_env "$PWD/bin/haven"
else
  omarchy agent look app --size "$size" --after "$after" --out "$out" -- \
    env $run_env "$PWD/bin/haven"
fi
