#!/bin/sh
# Build the Haven GUI binary into bin/haven.
set -e
cd "$(dirname "$0")/.."
mkdir -p bin
_tools/blood build haven.main -o bin/haven "$@"
