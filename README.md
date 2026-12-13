# zdots

Run one command to repaint the whole Arch + Hyprland desktop in two seconds.

```sh
ze theme set nord
```

That single command updates the terminal, bar, launcher, notifications, btop, GTK apps, Flameshot, Neovim, Zed, browsers, lock screen, login screen, and wallpaper across 21 themes. No app stays stuck in yesterday's palette.

`ze` is pronounced like "the", so every command reads like a tiny sentence. "ze theme set." "ze bg next." That is the whole joke and I am keeping it.

## Install

```sh
git clone https://github.com/mzloe/zdots.git ~/workspace/personal/zdots
cd ~/workspace/personal/zdots && ./install.sh
```

Start from a fresh Arch install with a user that can run sudo, and budget about 20 minutes. Pass a theme name like `./install.sh tokyo-night` if you do not want to start on `gruvbox-light`. When it finishes, log out and log back in.

For every step the installer runs, every flag, and partial re-runs, read [docs/install.md](docs/install.md).

## Every day

| Press | What happens |
| --- | --- |
| `SUPER + SHIFT + T` | Opens the theme carousel. Press it again to close. |
| `SUPER + SHIFT + W` | Opens the wallpaper carousel for the active theme. |
| `ALT + W` | Switches to the next wallpaper. |
| `ALT + V` | Opens clipboard history for text and images. |
| `Print` | Captures the active monitor and opens Flameshot's editor. |

In a terminal, run `ze theme pick`, `ze bg pick`, `ze bg next`, or `ze theme set <name>`. Note that `keyd` swaps your physical Alt and Win keys below the compositor (so the keycap labelled *Alt* sends `SUPER`) and maps physical *Caps Lock* to `Ctrl` on hold / `Esc` on tap. For the full map of keys, `ze` commands, and picker controls, read [docs/keys.md](docs/keys.md). For Ghostty, Zsh vi-mode, `fzf`, and Neovim shortcuts, read [docs/terminal-and-vim.md](docs/terminal-and-vim.md).

## How it works

`ze theme set` stages the theme into `~/.config/ze/current/theme/`, renders one template per app, and tells every running app to reload. If an app is not installed yet, `ze` skips it cleanly. Install it next month, run `ze theme set`, and it joins the party.

For the app-by-app breakdown and exact file paths, read [docs/theming.md](docs/theming.md). For the small set of things that touch root, read [trust boundaries](docs/theming.md#trust-boundaries).

## Previews

Desktop with rofi, the SDDM login greeter, and hyprlock. Each row comes from one `ze theme set`, captured in a headless compositor.

| | |
| --- | --- |
| catppuccin ![catppuccin](docs/previews/catppuccin.jpg) | catppuccin-latte ![catppuccin-latte](docs/previews/catppuccin-latte.jpg) |
| cyberpunk ![cyberpunk](docs/previews/cyberpunk.jpg) | gruvbox-light ![gruvbox-light](docs/previews/gruvbox-light.jpg) |
| post-apocalyptic-hacker ![post-apocalyptic-hacker](docs/previews/post-apocalyptic-hacker.jpg) | rose-pine ![rose-pine](docs/previews/rose-pine.jpg) |
| tokyo-night ![tokyo-night](docs/previews/tokyo-night.jpg) | |

## Make it yours

- Add a wallpaper by dropping an image into one folder (1 minute).
- Add a theme with a `colors.toml` file and a `backgrounds/` folder (15 minutes).
- Theme a new app with one template and one include line (10 minutes).
- Pull new upstream themes from omarchy with `ze theme sync` (5 minutes).

Step-by-step instructions live in [docs/customizing.md](docs/customizing.md).

## Credits

- [omarchy](https://github.com/omacom/omarchy) by David Heinemeier Hansson. The theme format, starter themes, colour resolver, template renderer, and image carousel came from there (MIT).
- [sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme) by Keyitdev. The `ze` login greeter, its icons, and a handful of wallpapers started there (GPL-3.0-or-later, same as this repo).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
