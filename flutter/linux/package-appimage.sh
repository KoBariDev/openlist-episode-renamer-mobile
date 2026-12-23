#!/usr/bin/env bash
# Package the Flutter Linux bundle as an AppImage.
# Usage: package-appimage.sh <bundle-dir> <version> <output.AppImage>
# Needs appimagetool on PATH (CI downloads it; locally it can be the
# appimagetool AppImage itself, run via --appimage-extract-and-run).
set -euo pipefail

BUNDLE=$1
VERSION=$2
OUT=$3
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

APPDIR=$(mktemp -d)/OpenListRenamer.AppDir
mkdir -p "$APPDIR/usr/bin"
cp -r "$BUNDLE"/. "$APPDIR/usr/bin/"
rm -f "$APPDIR/usr/bin/openlist-renamer.desktop" \
      "$APPDIR/usr/bin/openlist-renamer.png"
chmod +x "$APPDIR/usr/bin/openlist-renamer"

install -m644 "$SCRIPT_DIR/openlist-renamer.desktop" \
  "$APPDIR/openlist-renamer.desktop"
install -m644 "$SCRIPT_DIR/openlist-renamer.png" \
  "$APPDIR/openlist-renamer.png"
ln -s openlist-renamer.png "$APPDIR/.DirIcon"

cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
HERE=$(dirname "$(readlink -f "$0")")
exec "$HERE/usr/bin/openlist-renamer" "$@"
EOF
chmod +x "$APPDIR/AppRun"
chmod -R a+rX "$APPDIR"

export ARCH=x86_64
export VERSION
if command -v appimagetool >/dev/null 2>&1; then
  # Permissions are normalized above (a+rX); skip appimagetool's own
  # check, which misreads modes in some container setups.
  appimagetool --no-check-permissions "$APPDIR" "$OUT"
else
  echo "appimagetool not found on PATH" >&2
  exit 1
fi
echo "Built $OUT"
