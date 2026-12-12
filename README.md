# PastePop

**Win+V clipboard history for Linux.** Press <kbd>Super</kbd>+<kbd>V</kbd>, pick something you copied earlier, and it is pasted straight into the window you were typing in.

![PastePop popup](docs/screenshot.png)

- **Text and images.** Keeps your last 50 copies, with image thumbnails.
- **Pastes for you.** Choose an item and it lands in your text box. Terminals get <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>V</kbd> automatically.
- **Opens at your mouse,** just above the pointer, and always stays on screen, even on small laptop displays.
- **Search as you type,** <kbd>Shift</kbd>+<kbd>Delete</kbd> to remove an item, <kbd>Esc</kbd> to close.
- **Light.** About 40 MB of RAM. No Electron, no tray icon.
- **Respects password managers.** Copies marked as secrets are not stored.

## Requirements

- An **X11** session. Wayland is not supported yet.
- `python3` with GTK 3 bindings, `rofi`, `xdotool`, `xclip`, `xrandr`, `notify-send`. The installer adds them for you on apt, dnf and pacman systems.
- The <kbd>Super</kbd>+<kbd>V</kbd> shortcut is set up automatically on **Cinnamon** (Linux Mint), **GNOME**, **XFCE** and **MATE**. On other desktops, add a custom shortcut that runs `pastepop`.

## Install

### Debian, Ubuntu, Linux Mint (.deb)

Download `pastepop_<version>_all.deb` from the [Releases](../../releases) page, then:

```bash
sudo apt install ./pastepop_1.0.2_all.deb
```

Log out and back in. PastePop starts at login and sets up <kbd>Super</kbd>+<kbd>V</kbd> the first time it runs.

### Any distro (per user, from source)

```bash
git clone https://github.com/srvdevil/pastepop.git
cd pastepop
./install.sh
```

This installs to `~/.local/bin`, adds an autostart entry, binds <kbd>Super</kbd>+<kbd>V</kbd> and starts the background service right away.

## Usage

| Key | Action |
| --- | --- |
| <kbd>Super</kbd>+<kbd>V</kbd> | Open the clipboard history |
| <kbd>Enter</kbd> or click | Paste the selected item |
| Type | Search |
| <kbd>Shift</kbd>+<kbd>Delete</kbd> | Remove the selected item |
| <kbd>Esc</kbd> | Close |

From a terminal:

```bash
pastepop --clear     # delete the whole history
pastepop --version
```

History is stored in `~/.local/share/pastepop`, readable only by you. Set `PASTEPOP_MAX_ITEMS` in the daemon's environment to keep more or fewer items.

## Uninstall

```bash
./uninstall.sh          # keeps your history
./uninstall.sh --purge  # also deletes it
```

For the .deb: `sudo apt remove pastepop`, then run `pastepop-shortcut remove` if you want the shortcut gone.

## How it works

`pastepop-daemon` is a small Python/GTK process that listens for clipboard changes and saves each new copy. `pastepop` shows the list with rofi, puts your choice back on the clipboard with `xclip`, and presses <kbd>Ctrl</kbd>+<kbd>V</kbd> with `xdotool`. Because rofi never takes focus away from your window, the paste goes where you were typing.

## License

MIT
