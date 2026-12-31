#!/bin/sh
# Install wgpu-native v29 (the renderer pkg/ui links against) into ~/.local/wgpu-native.
set -e
ver=v29.0.1.1
dest="$HOME/.local/wgpu-native"
if [ -f "$dest/include/webgpu/webgpu.h" ] && [ -f "$dest/lib/libwgpu_native.so" ]; then
  echo "wgpu-native already present at $dest"
  exit 0
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/wgpu-native.XXXXXX")
curl -fsSL -o "$tmp/wgpu.zip" "https://github.com/gfx-rs/wgpu-native/releases/download/$ver/wgpu-linux-x86_64-release.zip"
unzip -q "$tmp/wgpu.zip" -d "$tmp/x"
mkdir -p "$dest"
cp -r "$tmp/x/include" "$tmp/x/lib" "$dest/"
chmod +x "$dest/lib/libwgpu_native.so"
rm -rf "$tmp"
echo "installed wgpu-native $ver to $dest"
