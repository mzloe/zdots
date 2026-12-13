# Keys and commands

Before you press anything, check what each physical keycap actually sends. Two small rules remap the bottom row so your thumbs do the heavy lifting instead of stretching for the Win key.

## Physical keys versus logical keys

| Physical keycap | What the system sees | Configured in |
| --- | --- | --- |
| Left or Right *Alt* | `SUPER` (main modifier) | `/etc/keyd/default.conf` |
| Left or Right *Win* | `ALT` (second modifier, and Arabic AltGr) | `/etc/keyd/default.conf` |
| *Caps Lock* | `Ctrl` (hold) / `Esc` (tap) | `/etc/keyd/default.conf` |
| Left *Ctrl* | `Caps Lock` | `/etc/keyd/default.conf` |
| Right *Ctrl* | `Control_R` (stays a real Ctrl, never emits `Esc`) | `/etc/keyd/default.conf` |

Why put the key remaps in [keyd](https://github.com/rvaiya/keyd) and keep language switching in Hyprland?

1. **Alt/Win and Caps Lock/Ctrl live in `keyd`.** `keyd` rewrites keys below the compositor, so Hyprland, SDDM, and TTYs all agree on `SUPER` and `Caps Lock`. Holding physical *Caps Lock* sends `Ctrl`, tapping it alone sends `Esc`, and physical *Left Ctrl* becomes `Caps Lock`. Doing Alt/Win in xkb breaks in Arabic because the second layout's AltGr rule overrides the option.
2. **Right Ctrl stays untouched.** Because `keyd` collapses right-side modifiers onto the left side by default, `ze/.local/share/ze/system/keyd-default.conf` binds `rightcontrol = rightcontrol` so your physical right Ctrl stays a plain `Control_R` (and never emits `Esc` on tap). See [Why rightcontrol is bound to itself](#why-rightcontrol-is-bound-to-itself) below.
3. **Language switching lives in Hyprland.** Press both `SUPER` keys together (both physical *Alt* keys) to toggle between US and Arabic. Hyprland catches both `Super_L + Super_R` and `Super_R + Super_L` and runs `hyprctl switchxkblayout all next`, so xkb never interferes.

All compositor keybinds live in `hypr/.config/hypr/modules/keybinds.lua`, and all `ze` commands live in `ze/.local/bin/ze`. For Ghostty, Zsh vi-mode, `fzf`, and Neovim shortcuts, read [terminal-and-vim.md](terminal-and-vim.md).

### Why rightcontrol is bound to itself

By design, `keyd` treats modifiers as abstract layers (`layer(control)`, `layer(shift)`, `layer(meta)`), and every modifier layer emits the left-side keycode (`leftcontrol`, `leftshift`, `leftmeta`) by default. Most apps check modifier masks and never notice, but tools that care about the specific right-side keycode break.

Upstream `rvaiya/keyd` issues and the fixes they introduced:

- **[#114](https://github.com/rvaiya/keyd/issues/114)** (closed). The maintainer confirmed left-side emission is intentional, then made self-binding (`rightshift = rightshift`, `rightcontrol = rightcontrol`) legal so users can opt out per key.
- **[#618](https://github.com/rvaiya/keyd/issues/618)** (open). Hyprland xkb options like `compose:rctrl` break because `keyd` emits `leftcontrol`. Self-bind `rightcontrol = rightcontrol`, or use `control = overload(control, rightcontrol)` when tap-only right Ctrl is enough.
- **[#773](https://github.com/rvaiya/keyd/issues/773)** (open). Apps like VirtualBox, `virt-manager`, and MangoHud lose their right-side host or overlay keys. Self-bind `rightcontrol = rightcontrol` and `rightshift = rightshift` in `[main]`.
- **[#624](https://github.com/rvaiya/keyd/issues/624)** (open). Self-binding fixes `Shift_R` and `Control_R` detection (for example in `fcitx`), with one trade-off. A self-bound key bypasses custom `[shift]` or `[control]` keyd layers. If you need both a custom layer and a right-side combo, emit the combo via `macro(rightshift+rightcontrol)` inside the layer instead.
- **[#697](https://github.com/rvaiya/keyd/issues/697)** (closed). Documents the same left-side collapse for `rightmeta` (`Super_R` becoming `Super_L`) and xkb options like `grp:shifts_toggle`.

In this repo, `keyd-default.conf` keeps `rightcontrol` and `rightmeta` (`rightalt = rightmeta`) distinct so `ctrl:swapcaps` and `Super_L + Super_R` both work. `rightshift` stays on `keyd`'s default, so add `rightshift = rightshift` to `ze/.local/share/ze/system/keyd-default.conf` (then run `ze install --system`) if a game, VM, or MangoHud ever needs `Shift_R`.

## Theme and wallpaper

| Key | Command | What happens |
| --- | --- | --- |
| `SUPER + SHIFT + T` | `ze theme pick` | Opens the theme preview carousel. Press again to close. |
| `SUPER + SHIFT + W` | `ze bg pick` | Opens the wallpaper carousel, then asks Desktop, Login screen, or Both. |
| `ALT + W` | `ze bg next` | Cycles to the next wallpaper. Add `--login` or `--both` for SDDM. |
| | `ze theme set <name>` | Applies a theme. `"Tokyo Night"` and `tokyo-night` both work. |

Inside any carousel, use arrow keys or Tab to move, type to filter, press Enter to apply, and press Esc to close.

## Screen and clipboard

| Key | What happens |
| --- | --- |
| `ALT + L` | Locks the screen with hyprlock. |
| `Print` | Captures the monitor under the cursor and opens Flameshot's editor. |
| `SHIFT + Print` | Lets you pick a region, then opens Flameshot's editor. |
| `ALT + V` | Toggles clipboard history for text and images. |

Inside the clipboard picker:

- Type to filter, press Enter to paste into the window underneath, or press Shift+Enter to copy without pasting.
- Press Ctrl+Enter to open a copied image in `imv`, or press Delete to drop one entry.
- Press Shift+Delete (or click Clear history) to wipe everything after a Yes/No prompt.
- Copies from KeePassXC never enter history. `cliphist` keeps 750 entries, and `wl-clip-persist` holds onto your clipboard even after you close the app you copied from.

## Apps

| Key | Opens |
| --- | --- |
| `SUPER + RETURN` | ghostty |
| `SUPER + F` | Thunar |
| `SUPER + B` | Brave |
| `SUPER + SHIFT + B` | Zen |
| `SUPER + SPACE` | App launcher (`rofi drun`) |

Quick extras for daily use:

- `SUPER + SHIFT + SPACE` opens the command runner (`rofi run`).
- `SUPER + T` toggles the top bar (waybar).
- `SUPER + N` toggles the notification centre (swaync).

## Windows and workspaces

| Key | What happens |
| --- | --- |
| `SUPER + H / J / K / L` | Moves focus left, down, up, or right. |
| `SUPER + SHIFT + H / J / K / L` | Swaps the active window in that direction. |
| `SUPER + 1` to `SUPER + 0` | Switches to that workspace. Add `SHIFT` to move the window there. |
| `SUPER + W` | Closes the active window. |
| `SUPER + V` / `SUPER + M` | Toggles floating / maximised state. |

Window extras:

- `SUPER + S` toggles the scratchpad workspace, and `SUPER + SHIFT + S` sends a window into it.
- `SUPER + P` toggles pseudo-tiling, and `ALT + J` flips the dwindle split direction.
- Hold `SUPER` and drag with left click to move a window, or right click to resize it.
- `SUPER` plus the scroll wheel steps through workspaces.
- `ALT + M` exits Hyprland.

## Every ze command

```
ze theme set <name> | list | pick | current | sync | color <key>|--all
ze bg    set <file> [--login | --both] | next [--login | --both] | pick | restore
ze install [--no-packages | --stow | --system] [theme-name]
```

- `ze theme sync` pulls upstream themes from omarchy and shows the diff. Read [customizing.md](customizing.md#pull-omarchys-new-themes).
- `ze theme color --all` prints every resolved colour in the active theme.
- `ze bg restore` runs at login to put your last wallpaper back.
- `ze install` runs `install.sh`. Read [install.md](install.md) for its flags.
