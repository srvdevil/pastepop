#!/usr/bin/env bash
# Remove PastePop for the current user. Add --purge to also delete the saved history.
set -u

stop_daemon() {
  local pidf="${XDG_DATA_HOME:-$HOME/.local/share}/pastepop/daemon.pid" pid
  pid="$(cat "$pidf" 2>/dev/null)" || return 0
  if [ -n "$pid" ] && tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | grep -q pastepop-daemon; then
    kill "$pid" 2>/dev/null || true
    sleep 0.3
  fi
}
BIN="${XDG_BIN_HOME:-$HOME/.local/bin}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/pastepop"

if [ -x "$BIN/pastepop-shortcut" ]; then "$BIN/pastepop-shortcut" remove
elif command -v pastepop-shortcut >/dev/null; then pastepop-shortcut remove; fi
stop_daemon
rm -f "$BIN/pastepop" "$BIN/pastepop-daemon" "$BIN/pastepop-shortcut" "$CONF/autostart/pastepop.desktop"
rm -rf "$CONF/pastepop"
if [ "${1:-}" = "--purge" ]; then rm -rf "$DATA"; echo "History deleted."; fi
echo "PastePop removed."
[ "${1:-}" = "--purge" ] || echo "Your clipboard history is kept in $DATA (run with --purge to delete it)."
