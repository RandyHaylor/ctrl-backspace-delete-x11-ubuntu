# ctrl-backspace-delete-x11-ubuntu

System-wide **Ctrl+Backspace = delete word backward** and **Ctrl+Delete = delete word forward** on X11 Ubuntu, working in every app — terminal, browser, GUI editors, and TUIs like Claude Code that don't expose a config knob for these keys.

## How it works

Uses [keyd](https://github.com/rvaiya/keyd) (kernel-level key remapping daemon) to intercept the keys at the input layer and emit standard `Ctrl+W` / `Alt+D` byte sequences instead. Because the remap happens before any application sees the keys, it works in everything that already honors `Ctrl+W` / `Alt+D` (which is most readline-based shells, terminal apps, GTK text widgets, and Electron apps).

## Why not just edit `~/.inputrc`?

`~/.inputrc` only affects bash readline. It does nothing inside terminal-UI apps that handle their own input (Claude Code, vim's command-line, fzf, htop, etc.). A keyd remap at the kernel/input layer covers all of them at once.

## Why not gnome-terminal keybindings?

VTE / gnome-terminal does not expose a "send arbitrary byte sequence on key X" config. So there's no way to do this purely terminal-side on GNOME.

## Requirements

- Ubuntu (or any Linux distro with systemd)
- X11 session — *should* also work on Wayland since keyd is kernel-level, but only X11 was tested here
- `git`, `make`, a C compiler, `sudo`
- keyd is **not** in Ubuntu's apt repos at the time of writing, so `install.sh` builds it from source

## Install

```bash
git clone https://github.com/RandyHaylor/ctrl-backspace-delete-x11-ubuntu
cd ctrl-backspace-delete-x11-ubuntu
sudo bash install.sh
```

The script:
1. Clones `rvaiya/keyd` into `/tmp/keyd`
2. Builds and installs keyd (`make && make install`)
3. Copies `default.cfg` to `/etc/keyd/default.cfg`
4. Enables and starts the `keyd` systemd service

## Test

In any app, type `one two three`, then:
- **Ctrl+Backspace** → deletes `three`
- **Ctrl+Delete** (with cursor at start of a line of words) → deletes the next word

## Config (`default.cfg`)

```
[ids]
*

[control]
backspace = C-w
delete = A-d
```

- `[ids] *` = grab all keyboards.
- `[control]` = layer that activates while Ctrl is held. keyd suppresses the held Ctrl when emitting the bound macro.
- `C-w` and `A-d` are keyd macro expressions (Ctrl+w and Alt+d, respectively).

## Uninstall

```bash
sudo bash uninstall.sh
```

Stops and disables the service and removes the config. Leaves the `keyd` binary installed; run `make uninstall` from `/tmp/keyd` if you want it gone too.

## Emergency

If a bad keyd config ever leaves your keyboard unusable, hold **backspace + escape + enter** simultaneously — keyd terminates itself. Or from another shell / SSH / TTY: `sudo systemctl stop keyd`.
