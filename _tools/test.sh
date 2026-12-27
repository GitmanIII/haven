#!/bin/sh
# Run Blood tests. Optional args are passed through (e.g. -k "monitors").
set -e
cd "$(dirname "$0")/.."
exec _tools/blood test "$@"
