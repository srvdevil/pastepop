#!/usr/bin/env bash
# PastePop installer (per user, no root needed except to install missing packages).
# Usage: ./install.sh            install for the current user
#        ./install.sh --no-deps  skip the package check
set -euo pipefail

stop_daemon() {
  local pidf="${XDG_DATA_HOME:-$HOME/.local/share}/pastepop/daemon.pid" pid
  pid="$(cat "$pidf" 2>/dev/null)" || return 0
  if [ -n "$pid" ] && tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | grep -q pastepop-daemon; then
    kill "$pid" 2>/dev/null || true
    sleep 0.3
  fi
}

cd "$(dirname "$(readlink -f "$0")")"
BIN="${XDG_BIN_HOME:-$HOME/.local/bin}"
AUTOSTART="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"

if [ "${XDG_SESSION_TYPE:-x11}" = "wayland" ]; then
  echo "Warning: you are on Wayland. PastePop currently works on X11 sessions only." >&2
fi

if [ "${1:-}" != "--no-deps" ]; then
  missing=()
  for c in python3 rofi xdotool xclip xrandr notify-send; do
    command -v "$c" >/dev/null 2>&1 || missing+=("$c")
  done
  python3 -c 'import gi; gi.require_version("Gtk","3.0"); from gi.repository import Gtk' \
    >/dev/null 2>&1 || missing+=("python3-gi")
  if [ ${#missing[@]} -gt 0 ]; then
    echo "Missing: ${missing[*]}"
    if command -v apt-get >/dev/null; then
      echo "Installing with apt (your password may be asked)..."
      sudo apt-get install -y python3 python3-gi gir1.2-gtk-3.0 rofi xdotool xclip x11-xserver-utils libnotify-bin
    elif command -v dnf >/dev/null; then
      sudo dnf install -y python3 python3-gobject gtk3 rofi xdotool xclip xrandr libnotify
    elif command -v pacman >/dev/null; then
      sudo pacman -S --needed python python-gobject gtk3 rofi xdotool xclip xorg-xrandr libnotify
    else
      echo "Please install these packages yourself, then run this script again." >&2
      exit 1
    fi
  fi
fi

mkdir -p "$BIN" "$AUTOSTART"
install -m 755 src/pastepop src/pastepop-daemon src/pastepop-shortcut "$BIN/"
sed "s|^Exec=.*|Exec=$BIN/pastepop-daemon|" data/pastepop-autostart.desktop > "$AUTOSTART/pastepop.desktop"

PATH="$BIN:$PATH" "$BIN/pastepop-shortcut" install
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/pastepop"
touch "${XDG_CONFIG_HOME:-$HOME/.config}/pastepop/shortcut-done"

stop_daemon
setsid -f "$BIN/pastepop-daemon" >/dev/null 2>&1 < /dev/null || true

echo
echo "PastePop is installed. Copy something, then press Super+V (the Windows key + V)."
