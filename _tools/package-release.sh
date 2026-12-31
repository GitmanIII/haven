#!/bin/sh
# Build the self-contained release tarball used by GitHub Releases (and from
# there by the Omarchy package repo, haven-bin AUR packages and mise).
#
#   _tools/package-release.sh [VERSION]
#
# Output (dist/):
#   haven-<ver>-linux-x86_64.tar.gz
#   SHA256SUMS
#
# Publish with:
#   gh release upload v<ver> dist/haven-<ver>-linux-x86_64.tar.gz dist/SHA256SUMS
#
# VERSION defaults to `version` in package.blood. The script also rewrites
# pkgver/pkgrel/sha256sums in packaging/omarchy-pkgs/PKGBUILD and
# packaging/aur/PKGBUILD when those files exist.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$ROOT"

VERSION=${1:-}
if [ -z "$VERSION" ]; then
  VERSION=$(sed -n 's/^[[:space:]]*version:[[:space:]]*"\([^"]*\)".*/\1/p' package.blood | head -n 1)
fi
[ -n "$VERSION" ] || { echo "package-release: no version in package.blood; pass VERSION" >&2; exit 2; }

WGPU_VERSION=v29.0.1.1
WGPU_LIB="${HOME}/.local/wgpu-native/lib/libwgpu_native.so"
[ -f "$WGPU_LIB" ] || { echo "package-release: $WGPU_LIB missing — run _tools/setup-wgpu.sh first" >&2; exit 1; }

NAME="haven-${VERSION}-linux-x86_64"
DIST="$ROOT/dist"
STAGE="$DIST/$NAME"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/haven-release.XXXXXX")
trap 'rm -rf "$TMP"' EXIT INT TERM

rm -rf "$STAGE" "$DIST/$NAME.tar.gz" "$DIST/SHA256SUMS"
mkdir -p "$STAGE/bin" "$STAGE/lib/haven" "$STAGE/share/licenses/wgpu-native" "$STAGE/_tools" "$STAGE/shell-plugin"

# Build the release binary with an $ORIGIN-relative rpath so one build works
# wherever the tarball is unpacked:
#   tarball / mise:       bin/haven            + lib/haven/libwgpu_native.so
#   _tools/install.sh:    ~/.local/bin/haven   + ~/.local/lib/haven/libwgpu_native.so
#   system packages:      /usr/lib/haven/haven (+ libwgpu_native.so beside it)
cat > "$TMP/cc" <<'EOF'
#!/bin/sh
case " $* " in
  *" -c "*|*" -S "*|*" -E "*) exec clang "$@" ;;
  *) exec clang -Wl,-rpath,'$ORIGIN' -Wl,-rpath,'$ORIGIN/../lib/haven' "$@" ;;
esac
EOF
chmod +x "$TMP/cc"
echo "Building Haven $VERSION (release rpath)..."
BLOOD_CC="$TMP/cc" _tools/blood build haven.main -o "$STAGE/bin/haven"

cp "$WGPU_LIB" "$STAGE/lib/haven/libwgpu_native.so"
chmod 755 "$STAGE/lib/haven/libwgpu_native.so"
for lic in LICENSE.MIT LICENSE.APACHE; do
  curl -fsSL "https://raw.githubusercontent.com/gfx-rs/wgpu-native/${WGPU_VERSION}/${lic}" \
    -o "$STAGE/share/licenses/wgpu-native/${lic}"
done

cp -R assets "$STAGE/assets"
cp -R shell-plugin/background "$STAGE/shell-plugin/background"
cp _tools/install.sh _tools/install-plugin.sh _tools/uninstall.sh "$STAGE/_tools/"
cp README.md README.extended.md CHANGELOG.md "$STAGE/"
if [ -f LICENSE ]; then cp LICENSE "$STAGE/LICENSE"; fi

EPOCH=${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct 2>/dev/null || date +%s)}
( cd "$DIST" && tar --sort=name --mtime="@${EPOCH}" --owner=0 --group=0 --numeric-owner -cf - "$NAME" | gzip -n -9 > "$NAME.tar.gz" )
rm -rf "$STAGE"
( cd "$DIST" && sha256sum "$NAME.tar.gz" > SHA256SUMS )

SHA=$(cut -d' ' -f1 "$DIST/SHA256SUMS")
for pkg in "$ROOT/packaging/omarchy-pkgs/PKGBUILD" "$ROOT/packaging/aur/PKGBUILD"; do
  [ -f "$pkg" ] || continue
  sed -i \
    -e "s/^pkgver=.*/pkgver=${VERSION}/" \
    -e "s/^pkgrel=.*/pkgrel=1/" \
    -e "s/^sha256sums=.*/sha256sums=('${SHA}')/" \
    "$pkg"
done

echo
echo "Wrote:"
echo "  $DIST/$NAME.tar.gz"
echo "  $DIST/SHA256SUMS"
echo "  sha256 $SHA"
echo
echo "Publish:"
echo "  gh release upload v${VERSION} dist/$NAME.tar.gz dist/SHA256SUMS"
