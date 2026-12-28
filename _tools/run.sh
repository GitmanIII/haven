#!/bin/sh
# Build if needed and run Haven (GUI with no args, CLI with args).
set -e
cd "$(dirname "$0")/.."
[ -x bin/haven ] || _tools/build.sh
export LD_LIBRARY_PATH="${HOME}/.local/wgpu-native/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export HAVEN_THEME_HELPER="$PWD/assets/haven-theme-apply.sh"
exec bin/haven "$@"
