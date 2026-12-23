#!/usr/bin/env bash
# Package the Flutter Linux bundle as a .deb.
# Usage: package-deb.sh <bundle-dir> <version> <output.deb>
set -euo pipefail

BUNDLE=$1
VERSION=$2
OUT=$3
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

ROOT=$(mktemp -d)
trap 'rm -rf "$ROOT"' EXIT

mkdir -p "$ROOT/DEBIAN" \
         "$ROOT/usr/lib/openlist-renamer" \
         "$ROOT/usr/bin" \
         "$ROOT/usr/share/applications" \
         "$ROOT/usr/share/icons/hicolor/512x512/apps"

cp -r "$BUNDLE"/. "$ROOT/usr/lib/openlist-renamer/"
# The desktop entry/icon ship inside the bundle for the tar.gz; the deb
# installs them to the standard locations instead.
rm -f "$ROOT/usr/lib/openlist-renamer/openlist-renamer.desktop" \
      "$ROOT/usr/lib/openlist-renamer/openlist-renamer.png"

cat > "$ROOT/usr/bin/openlist-renamer" <<'EOF'
#!/bin/sh
exec /usr/lib/openlist-renamer/openlist-renamer "$@"
EOF
chmod +x "$ROOT/usr/bin/openlist-renamer" \
         "$ROOT/usr/lib/openlist-renamer/openlist-renamer"

install -m644 "$SCRIPT_DIR/openlist-renamer.desktop" \
  "$ROOT/usr/share/applications/openlist-renamer.desktop"
install -m644 "$SCRIPT_DIR/openlist-renamer.png" \
  "$ROOT/usr/share/icons/hicolor/512x512/apps/openlist-renamer.png"

INSTALLED_SIZE=$(du -sk "$ROOT/usr" | cut -f1)
cat > "$ROOT/DEBIAN/control" <<EOF
Package: openlist-renamer
Version: $VERSION
Section: utils
Priority: optional
Architecture: amd64
Depends: libgtk-3-0, libglib2.0-0, libstdc++6, libc6
Installed-Size: $INSTALLED_SIZE
Maintainer: KoBariDev <xzzya03@gmail.com>
Homepage: https://github.com/kobaridev/openlist-episode-renamer-mobile
Description: OpenList 影视重命名
 连接 OpenList 服务器，按 TMDB 标准批量重命名影视文件
 （剧集 剧名.S01E01.集名 / 电影 片名 (年份)），
 支持字幕同名文件同步改名。
EOF

chmod 755 "$ROOT" "$ROOT/DEBIAN"
chmod -R a+rX "$ROOT/usr"

dpkg-deb --build --root-owner-group "$ROOT" "$OUT"
echo "Built $OUT"
