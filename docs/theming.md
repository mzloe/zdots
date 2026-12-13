# What a theme set does

```sh
ze theme set tokyo-night
```

Two seconds later, every app on the desktop wears the same palette. This page walks through those two seconds in order and names every file `ze` touches.

## The short version

1. `ze` copies the theme directory into `~/.config/ze/current/theme/`.
2. `ze` renders every template in `templates/` into that directory with the theme's colours.
3. `ze` reloads every running app. Each app includes the rendered file from its own config, so no app hardcodes a palette.
4. `ze` updates both wallpaper symlinks, setting the desktop to the theme's first wallpaper and the login screen to `login.*` if one exists.

All active theme state lives under one directory:

```
~/.config/ze/current/
  theme.name          active theme name
  theme/              staged copy of themes/<name> plus rendered files
  background          symlink to the desktop wallpaper
  login-background    symlink to the login-screen wallpaper
```

## Step 1: staging the theme

Pass either `tokyo-night` or `"Tokyo Night"`. `ze theme set` lowercases the name, replaces spaces with hyphens, and looks up `ze/.local/share/ze/themes/<name>/`.

`ze` copies and renders everything inside `~/.config/ze/current/next-theme/` first, then swaps it into `theme/` only after rendering succeeds. If something fails halfway through, your current theme stays intact. A lock file stops overlapping runs, so mashing `SUPER + SHIFT + T` breaks nothing.

## Step 2: colours and templates

Every theme defines its palette in `colors.toml`. Here is `tokyo-night`:

```toml
mode = "dark"

accent = "#7aa2f7"
selection = "#292e42"
muted = "#414868"

background = "#1a1b26"
dark_background = "#13141c"
darker_background = "#0e0e14"
lighter_background = "#24283b"

foreground = "#a9b1d6"
dark_foreground = "#565f89"
light_foreground = "#b4bee6"
bright_foreground = "#c0caf5"

red = "#f7768e"
yellow = "#e0af68"
orange = "#eb927b"
green = "#9ece6a"
cyan = "#449dab"
blue = "#7aa2f7"
magenta = "#ad8ee6"
brown = "#75493d"

bright_red = "#ff7a93"
bright_yellow = "#ff9e64"
bright_green = "#b9f27c"
bright_cyan = "#0db9d7"
bright_blue = "#7da6ff"
bright_magenta = "#bb9af7"
```

You do not have to fill in every key. `lib/colors.sh` derives missing shades (like `dark_background` from `background`), aliases `purple` and `magenta`, supports omarchy's older key names, and guesses `mode` from background brightness when omitted. It follows omarchy's exact rules so upstream themes render as designed.

Inspect the resolved palette from a terminal at any time:

```sh
ze theme color --all
ze theme color accent
```

Templates sit in `ze/.local/share/ze/templates/`, one per app:

```
btop.theme.tpl     fzf.zsh.tpl        ghostty.conf.tpl  gtk.css.tpl
hyprland.lua.tpl   hyprlock.conf.tpl  rofi.rasi.tpl     sddm.conf.tpl
swaync.css.tpl     t3code.json.tpl    waybar.css.tpl    zed.json.tpl
```

`ze` strips `.tpl` when writing to `~/.config/ze/current/theme/` (`btop.theme.tpl` becomes `btop.theme`). Templates support these placeholders:

| Placeholder | Result |
| --- | --- |
| `{{ accent }}` | `#7aa2f7` |
| `{{ accent_strip }}` | `7aa2f7` |
| `{{ accent_rgb }}` | `122,162,247` |
| `{{ mix background accent 20% }}` | `background` blended 20% towards `accent` |
| `{{ hypr_gradient accent muted }}` | A Hyprland gradient string, falling back to `muted` |

`{{ gradient_start accent }}` gives you just the first colour of that gradient.

Hand-written files inside a theme always win. If a theme ships its own `btop.theme`, `ze` skips `btop.theme.tpl` for that theme.

## Step 3: telling the apps

Each app has a reload function in `ze/.local/share/ze/lib/apply.sh`. Every function exits quietly when its app is missing, so anything you install next month gets themed automatically on your next `ze theme set`.

### Hyprland, ghostty, rofi, waybar, swaync, and btop

These apps include the rendered file directly from their own configs and only need a reload signal:

| App | How it reads the theme | Reload trigger |
| --- | --- | --- |
| Hyprland | `modules/theme.lua` calls `dofile()` on `hyprland.lua` | `hyprctl reload` |
| ghostty | `config-file = ?~/.config/ze/current/theme/ghostty.conf` | `SIGUSR2` |
| rofi | `@import "~/.config/ze/current/theme/rofi.rasi"` | None, reads on launch |
| waybar | `@import "../ze/current/theme/waybar.css"` | `SIGUSR2` |
| swaync | `@import "../ze/current/theme/swaync.css"` | `swaync-client -rs` |

`btop` is the quirky sibling. It refuses to load a theme outside `~/.config/btop/themes/`, so `ze` keeps a `current.theme` symlink there pointing at the rendered file and sends `SIGUSR2`.

### Flameshot

Flameshot rewrites `flameshot.ini` every time you touch its settings, which would destroy a symlink. Instead, `ze` calls `flameshot config` to set the main colour to `accent` and the contrast colour to `background`. Running instances watch the ini file and repaint themselves.

### GTK

`ze` updates GTK in two passes. First, it sets `color-scheme`, `gtk-theme` (`Adwaita` or `Adwaita-dark`), and `icon-theme` (the Yaru variant from `icons.theme`) via `gsettings`, and mirrors them to `~/.config/gtk-3.0/settings.ini` and `~/.config/gtk-4.0/settings.ini` so `nwg-look` stays in sync. Second, both `gtk.css` files import the rendered `gtk.css` to override Adwaita's named colours.

One GTK3 quirk to know up front. GTK3 apps like Thunar compile Adwaita's colours in, so they follow the light/dark switch and icon set, while full palette overrides apply to GTK4 and libadwaita apps.

If a theme requests a Yaru variant that is not installed (for example, `vantablack` asks for `Yaru-gray`), `ze` falls back to plain `Yaru`. Any value that is not a plain directory name also falls back.

Apps launched as root through `pkexec` (like GParted) read `/root`'s GTK config instead of yours, which used to make them open in blinding light Adwaita. A small root-owned helper at `/usr/local/bin/ze-root-gtk` writes only the light/dark mode and icon set into `/root/.config/gtk-3.0/settings.ini` and `gtk-4.0/settings.ini`. Its sudoers rule accepts only `light|dark <icon-theme>`. Root never loads your `gtk.css`.

### Browsers

Brave, Chromium, and Chrome read their window frame colour from managed policy files (`/etc/brave/policies/managed/color.json`, `/etc/chromium/...`, `/etc/opt/chrome/...`). Because `/etc` needs root, `install.sh` puts a tiny root-owned helper at `/usr/local/bin/ze-browser-policy` with a sudoers rule that allows exactly one six-digit hex colour argument. `ze theme set` invokes it with `sudo -n` (no password prompt) and tells running browsers to reload policies.

`ze` uses the theme's `chromium.theme` if present, otherwise `background`. Zen and Firefox do not support this policy and follow the GTK light/dark switch instead.

### Zsh, Starship, `fzf`, and `bat`

`ze` renders `fzf.zsh.tpl` into `~/.config/ze/current/theme/fzf.zsh`. `zsh/.zshrc` re-reads that file via a `precmd` hook before each prompt, so even already-open terminals pick up the new `fzf` and `fzf-tab` colours right after `ze theme set`. Starship (`zsh/.config/starship.toml`), `zsh-autosuggestions`, and `bat` (`BAT_THEME=ansi`) use Ghostty's ANSI 0–15 palette, so they repaint automatically whenever Ghostty reloads.

### Neovim

Omarchy themes ship a `neovim.lua` in LazyVim's plugin-spec format. `ze` parses out the plugin repo, colorscheme name, and background mode, then writes a tiny `nvim.lua` next to the theme:

```lua
return { repo = "folke/tokyonight.nvim", colorscheme = "tokyonight", background = "dark" }
```

`nvim/.config/nvim/lua/theme.lua` reads that file, installs missing theme plugins with `vim.pack.add`, and applies the colorscheme. Because the repo name comes from the theme, Neovim asks before cloning any new theme plugin. Running Neovim instances receive `SIGUSR1` and reload on the spot. Themes without a `neovim.lua` fall back to Neovim's built-in `default` scheme in the matching light/dark mode.

### Zed and T3 Code

Both editors read a standalone theme JSON file. `ze` writes Zed's theme to `~/.config/zed/themes/ze.json`, and `zed/.config/zed/settings.json` selects `"Ze"` so Zed repaints right away. T3 Code's theme lands in `~/.t3/userdata/themes/ze.json`. Pick `"ze"` once in T3 Code's appearance settings and it tracks every theme change after that.

### hyprlock and hypridle

`hyprlock/.config/hypr/hyprlock.conf` sources the rendered `hyprlock.conf`, giving you a blurred desktop wallpaper, clock, date, and themed password input. `hypridle` locks after 5 minutes, turns the screen off at 10, suspends at 30, and always locks before sleep. Press `ALT + L` to lock right now.

### SDDM

The login greeter is a small Qt6 theme installed to `/usr/share/sddm/themes/ze`. `install.sh` copies it as root once and hands ownership of its `current/` folder to your user. On every `ze theme set`, `ze` writes `current/theme.conf` and copies the login wallpaper to `current/background.<ext>` without needing sudo. If a matching `.mp4` sits beside the wallpaper, `ze` copies it too and the greeter plays it as a background video.

Because your user owns `current/`, the greeter strictly loads only `current/background.<ext>` and `current/video.mp4`. Any other path or URL in `theme.conf` is ignored.

WebP wallpapers need `qt6-imageformats`, which `packages/pacman.txt` already installs.

## Step 4: wallpapers

`ze` tracks two wallpaper symlinks inside `~/.config/ze/current/`:

- `background` is your desktop wallpaper, rendered by [awww](https://codeberg.org/LGFae/awww) with a one-second fade.
- `login-background` is your login wallpaper, copied into SDDM's `current/` folder.

`ze theme set` points the desktop at the theme's first wallpaper (sorted alphabetically, hence `0-`, `1-`, `2-`) and points SDDM at `login.*` if the theme has one, otherwise the same wallpaper. After that, `ze bg next`, `ze bg set`, and `ze bg pick` accept `--login` or `--both` when you want to change SDDM too.

Each theme collects wallpapers from its own `backgrounds/` directory plus `ze/.local/share/ze/backgrounds/<theme>/`. Putting personal images in the second folder keeps `ze theme sync` away from them.

At login, Hyprland's autostart runs `ze bg restore` to launch `awww` and draw whatever `background` points to.

## Trust boundaries

Everything that runs with more privileges than your user, and the exact inputs it accepts:

- **Two sudoers rules, two tiny helpers.** `/usr/local/bin/ze-browser-policy` and `/usr/local/bin/ze-root-gtk` are root-owned scripts. Rules in `/etc/sudoers.d/` let the `wheel` group run them without a password using strict arguments, either six hex digits for browser colour or `light|dark` plus one icon-theme name for GTK. Both scripts pin `PATH` and `TMPDIR`, re-validate arguments, and write only their fixed target files. `install.sh` checks every rule with `visudo -cf` before installing it so a typo cannot lock out sudo.
- **The SDDM greeter reads files you own.** `/usr/share/sddm/themes/ze/current/` belongs to your user so login wallpapers update without sudo. The greeter runs as the `sddm` user before login and loads only `current/background.<ext>` and `current/video.mp4`, decoded by Qt's image plugins and ffmpeg. `ze bg set` verifies the file is a real image before copying it.
- **Theme files can run code.** Hyprland executes `hyprland.lua`, hyprlock and ghostty run commands in their conf files, and Neovim clones the repo in `neovim.lua`. Every theme in this repo was reviewed before commit. `ze theme sync` flags code files and shows the diff before you commit, and Neovim prompts before installing a new colorscheme plugin. Read any third-party theme before adding it.
- **AUR packages build from unverified source.** `yay` shows every PKGBUILD before building, while official pacman packages are signed by Arch.
