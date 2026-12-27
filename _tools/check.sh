#!/bin/sh
# Typecheck + ownership check. Optional args are passed through (e.g. a file).
set -e
cd "$(dirname "$0")/.."
exec _tools/blood check "$@"
