# Install

Run these two lines on a fresh Arch machine, then log out and back in.

```sh
git clone https://github.com/mzloe/zdots.git ~/workspace/personal/zdots
cd ~/workspace/personal/zdots && ./install.sh
```

You need a fresh Arch install, a network connection, and a user with sudo access. Budget about 20 minutes. Pacman handles most of that unattended. The AUR builds take the rest and pause to show you each PKGBUILD, so stay near the keyboard instead of walking away for coffee.

## The three steps

1. Clone the repo where you plan to keep it. GNU stow symlinks every config back into this directory, so moving the folder later makes every app forget its settings.

   ```sh
   git clone https://github.com/mzloe/zdots.git ~/workspace/personal/zdots
   cd ~/workspace/personal/zdots
   ```

2. Run the installer. Pass a theme name if you want to start with something other than `gruvbox-light`.

   ```sh
   ./install.sh
   ./install.sh tokyo-night
   ```

3. Log out and back in. SDDM loads the `ze` greeter and Hyprland starts with your theme already painted across every app.

## What the installer does, in order

1. Installs the 105 pacman packages listed in `packages/pacman.txt` unattended, because official Arch packages are signed.
2. Clones and builds `yay`, then installs the 7 AUR packages in `packages/aur.txt`. `yay` pauses on every PKGBUILD because AUR packages are unsigned and you are the reviewer.
3. Enables `sddm`, `NetworkManager`, and `bluetooth`.
4. Symlinks every config directory into `$HOME` with GNU stow. If a real file is already in the way, the installer renames it to `<name>.bak.<timestamp>` and deletes nothing.
5. Installs the SDDM greeter, installs and enables the `keyd` keyboard remap, installs the two sudo helpers, and runs `ze theme set`.

## Running one part again

`ze install` points at `install.sh`. Re-run the whole thing or just the piece you changed.

| Command | What it runs | Time |
| --- | --- | --- |
| `ze install` | Everything above | 20 minutes |
| `ze install --no-packages` | Everything except pacman and the AUR | 1 minute |
| `ze install --stow` | Only relinks config files into `$HOME` | 5 seconds |
| `ze install --system` | Only refreshes the SDDM greeter, `keyd`, and the two sudo helpers, then re-applies the theme | 10 seconds, one sudo prompt |
| `ze install <theme>` | Full run, starting on `<theme>` | 20 minutes |

Pick the flag that matches what you changed:

- Added a new file inside `hypr/`, `rofi/`, or another stowed folder that the app cannot see yet? Run `ze install --stow`.
- Edited a sudo helper, a sudoers rule, the SDDM greeter QML, or `keyd-default.conf`? Run `ze install --system`.
- Setting up a brand-new machine? Run `ze install`.

## The package lists

`packages/pacman.txt` groups packages by job with a comment above each group. `packages/aur.txt` has seven lines, one package per line.

Two things to check before your first run:

- The hardware group targets an Intel laptop. Swap `intel-ucode` and `vulkan-intel` for your own CPU and GPU packages before running `./install.sh`.
- The installer refuses any line starting with `-`, so a typo in a list cannot slip a flag into `pacman`.

## What runs as root

Only four pieces touch root. Those are the two helpers with argument-locked sudoers rules, the SDDM greeter files under `/usr/share/sddm/themes/ze`, and the `keyd` service reading `/etc/keyd/default.conf`.

For the exact security rules and what each helper accepts or refuses, read [trust boundaries](theming.md#trust-boundaries).
