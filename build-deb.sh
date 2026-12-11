#!/usr/bin/env bash
# Build build/pastepop_<version>_all.deb (needs dpkg-deb).
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
VERSION="$(python3 src/pastepop --version | awk '{print $2}')"
ROOT="build/pastepop_${VERSION}_all"
rm -rf "$ROOT"
install -d "$ROOT/DEBIAN" "$ROOT/usr/bin" "$ROOT/etc/xdg/autostart" \
           "$ROOT/usr/share/applications" "$ROOT/usr/share/doc/pastepop"
install -m 755 src/pastepop src/pastepop-daemon src/pastepop-shortcut "$ROOT/usr/bin/"
install -m 644 data/pastepop-autostart.desktop "$ROOT/etc/xdg/autostart/pastepop.desktop"
install -m 644 data/pastepop.desktop "$ROOT/usr/share/applications/pastepop.desktop"
install -m 644 LICENSE "$ROOT/usr/share/doc/pastepop/copyright"
install -m 644 README.md "$ROOT/usr/share/doc/pastepop/README.md"
cat > "$ROOT/DEBIAN/control" <<CTRL
Package: pastepop
Version: $VERSION
Section: utils
Priority: optional
Architecture: all
Depends: python3, python3-gi, gir1.2-gtk-3.0, rofi, xdotool, xclip, x11-xserver-utils, libnotify-bin
Installed-Size: $(du -sk "$ROOT/usr" | cut -f1)
Maintainer: PastePop contributors <noreply@github.com>
Homepage: https://github.com/srvdevil/pastepop
Description: Win+V style clipboard history popup for Linux (X11)
 Press Super+V to see the last 50 things you copied (text and images),
 pick one and it is pasted straight into the window you were typing in.
 Lightweight (about 40 MB of RAM), searchable, dark macOS-like look.
CTRL
cat > "$ROOT/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -e
echo "PastePop installed. Log out and back in (or run 'pastepop-daemon &'),"
echo "then press Super+V. The shortcut is set up automatically on first start."
POST
chmod 755 "$ROOT/DEBIAN/postinst"
dpkg-deb --root-owner-group --build "$ROOT" >/dev/null
echo "Built $ROOT.deb"
