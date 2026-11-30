# Keys and commands

`SUPER` is the main modifier, `ALT` the second. The two keys are swapped below
the compositor by [keyd](https://github.com/rvaiya/keyd): the key labelled
*Alt* sends `SUPER` and the key labelled *Win* sends `ALT`. Every app, the
login screen and the TTYs see the same swap, and Arabic keeps its AltGr on the
key labelled *Win*. The rule is `/etc/keyd/default.conf`, installed from
`ze/.local/share/ze/system/keyd-default.conf`.

`ctrl:swapcaps` makes the physical *Caps* key a Ctrl and the physical left Ctrl
a Caps Lock. keyd folds both Ctrl keys onto left Control by default, which would
also turn the right Ctrl into Caps Lock; the rule keeps `rightcontrol` as
itself, so the right Ctrl stays a real Ctrl.

Press both `SUPER` keys together (both physical *Alt* keys) to switch between
the US and Arabic layouts. That is a Hyprland bind on `Super_L + Super_R`,
so nothing in xkb is involved.

Everything below is in `hypr/.config/hypr/modules/keybinds.lua`, and the `ze`
commands are in `ze/.local/bin/ze`.

## Theme and wallpaper

| Key | Command | What happens |
| --- | --- | --- |
| `SUPER + SHIFT + T` | `ze theme pick` | a carousel of theme previews. Same key again closes it |
| `SUPER + SHIFT + W` | `ze bg pick` | a carousel of the theme's wallpapers, then a question: Desktop, Login screen or Both |
| `ALT + W` | `ze bg next` | the next wallpaper. Add `--login` or `--both` for the login screen |
| | `ze theme set <name>` | apply a theme. `"Tokyo Night"` and `tokyo-night` both work |

In a carousel: arrows or Tab move, typing filters, Enter applies, Esc closes.

## Screen and clipboard

| Key | What happens |
| --- | --- |
| `ALT + L` | lock the screen |
| `Print` | screenshot the monitor under the cursor, then Flameshot's editor |
| `SHIFT + Print` | pick a region first, then the editor |
| `ALT + V` | clipboard history, text and images. Same key again closes it |

In the clipboard history: typing filters, Enter pastes into the window
underneath, Shift+Enter only copies, Ctrl+Enter opens an image in imv, Delete
removes the entry. Shift+Delete or the Clear history button wipes everything
after a Yes/No prompt. Copies from KeePassXC are never recorded. cliphist
keeps its default of 750 entries. The clipboard survives closing the window
you copied from, which Wayland does not do on its own; wl-clip-persist keeps
a copy and serves it.

## Apps

| Key | Opens |
| --- | --- |
| `SUPER + RETURN` | ghostty |
| `SUPER + F` | Thunar |
| `SUPER + B` | Brave |
| `SUPER + SHIFT + B` | Zen |
| `SUPER + SPACE` | the launcher (rofi drun) |

Also: `SUPER + SHIFT + SPACE` runs a command (rofi run), `SUPER + T` hides or
shows the bar, `SUPER + N` opens the notification centre.

## Windows

| Key | What happens |
| --- | --- |
| `SUPER + H / J / K / L` | focus left, down, up, right |
| `SUPER + SHIFT + H / J / K / L` | move the window that way |
| `SUPER + 1` to `SUPER + 0` | go to that workspace. Add `SHIFT` to send the window there |
| `SUPER + W` | close the window |
| `SUPER + V` / `SUPER + M` | float / maximise |

Also: `SUPER + S` shows the scratchpad workspace (`SUPER + SHIFT + S` sends a
window to it), `SUPER + P` pseudo-tiles, `ALT + J` toggles the split, `SUPER`
plus a mouse button drags (left) or resizes (right), and `ALT + M` leaves
Hyprland.

## Every ze command

```
ze theme set <name> | list | pick | current | sync | color <key>|--all
ze bg    set <file> [--login | --both] | next [--login | --both] | pick | restore
ze install [--no-packages | --stow | --system] [theme-name]
```

- `ze theme sync` pulls new themes from omarchy and shows you the diff. See
  [customizing.md](customizing.md#pull-omarchys-new-themes).
- `ze theme color --all` prints the current theme's full resolved palette.
- `ze bg restore` runs at login and puts the remembered wallpaper back.
- `ze install` is `install.sh`. The flags are in [install.md](install.md).
