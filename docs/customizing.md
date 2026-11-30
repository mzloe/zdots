# Make it yours

Pick what you want to change and jump straight there:

1. [Add a wallpaper to a theme](#add-a-wallpaper-to-a-theme) (1 minute)
2. [Add a theme](#add-a-theme) (15 minutes)
3. [Theme another app](#theme-another-app) (10 minutes)
4. [Pull omarchy's new themes](#pull-omarchys-new-themes) (5 minutes)

## Add a wallpaper to a theme

`ze bg pick`, `ze bg next`, and `ze theme set` read wallpapers from two folders.

| Folder | Read from | Shows up in picker |
| --- | --- | --- |
| `ze/.local/share/ze/backgrounds/<theme>/` | The repo directly | Right away |
| `ze/.local/share/ze/themes/<theme>/backgrounds/` | The copy staged by the last theme set | After `ze theme set <theme>` |

Put personal wallpapers in the first folder so `ze theme sync` never touches them. Put wallpapers that ship with a theme in the second folder. `jpg`, `jpeg`, `png`, `gif`, `bmp`, and `webp` all work, and `ze` reads the repo directly so you do not need to restow.

### Option A: personal wallpaper, visible right away

1. Copy the image into the theme's personal wallpaper folder (create it if needed).

   ```sh
   mkdir -p ze/.local/share/ze/backgrounds/tokyo-night
   cp ~/Pictures/sunset.jpg ze/.local/share/ze/backgrounds/tokyo-night/sunset.jpg
   ```

2. Press `SUPER + SHIFT + W`. Your image is already waiting in the carousel.

### Option B: ship it as part of the theme

1. Copy the image into the theme's `backgrounds/` folder with a number prefix. Wallpapers sort alphabetically, and the first one becomes the theme's default desktop wallpaper.

   ```sh
   cp ~/Pictures/sunset.jpg ze/.local/share/ze/themes/tokyo-night/backgrounds/4-sunset.jpg
   ```

2. Re-apply the theme to refresh the staged copy. This resets your desktop to the theme's first wallpaper, so pick the new one right after.

   ```sh
   ze theme set tokyo-night
   ```

Handy extras for both options:

- Drop an `.mp4` with the same base name next to an image to play it as a video on the login screen while the desktop keeps the still frame.
- Make an image the theme's default login wallpaper by symlinking `login.*` to it, for example `ln -sf backgrounds/4-sunset.jpg ze/.local/share/ze/themes/tokyo-night/login.jpg`.
- The carousel caches thumbnails by file size and modification time, so replacing an image updates its thumbnail automatically next time you open the picker.

## Add a theme

Create a directory inside `ze/.local/share/ze/themes/`. Only `colors.toml` and `backgrounds/` are required.

```
themes/my-theme/
  colors.toml                     required, the palette
  backgrounds/                    required, at least one image
  login.png                       optional, default login-screen wallpaper
  preview.png                     optional, what the theme picker shows
  neovim.lua                      optional, Neovim colorscheme in omarchy's format
  icons.theme                     optional, a Yaru variant like Yaru-magenta
  chromium.theme                  optional, "r,g,b" for the browser frame
  btop.theme, ghostty.conf, ...   optional, hand-written files that override templates
```

Watch out before dropping in a theme someone sent you. Four files execute code instead of just listing colours. Hyprland runs `hyprland.lua`, hyprlock and ghostty run commands named in `hyprlock.conf` and `ghostty.conf`, and Neovim clones the repo in `neovim.lua`. Read those four first.

1. Create `ze/.local/share/ze/themes/my-theme/` and copy a `colors.toml` from whichever of the 21 themes is closest to what you want.
2. Edit the colours. Set `mode` to `"dark"` or `"light"`, then pick `accent`, `background`, and `foreground`. `ze` derives missing keys automatically, though hand-picking `dark_background`, `darker_background`, and `lighter_background` makes panels look sharper.
3. Put at least one image in `backgrounds/`. Prefix filenames with `0-`, `1-`, `2-` to control their sort order.
4. Run `ze theme set my-theme`.

Three details that save head-scratching later:

- `login.*` can be a symlink into `backgrounds/`. When present, `ze theme set` sends it to SDDM and puts the first `backgrounds/` image on the desktop.
- Without a `preview.png`, `ze theme pick` falls back to the theme's first background. The 21 shipped previews are 1799 by 1012 renders of the real desktop. Yes, 1799. No, I do not know either.
- `neovim.lua` uses a LazyVim plugin spec. Copy one from an existing theme and swap the repo and colorscheme name:

  ```lua
  return {
    { "folke/tokyonight.nvim", priority = 1000 },
    { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight-night" } },
  }
  ```

## Theme another app

`ze` renders a template into `~/.config/ze/current/theme/`, and the app includes that rendered file. Three steps, about 10 minutes.

1. Write `ze/.local/share/ze/templates/<name>.tpl`. `ze` strips `.tpl` when rendering. Check [step 2 of theming.md](theming.md#step-2-colours-and-templates) for the placeholder syntax, or dump every available key for your active theme right now:

   ```sh
   ze theme color --all
   ```

   Here is a minimal CSS template:

   ```css
   @define-color bg {{ background }};
   @define-color fg {{ foreground }};
   @define-color accent {{ accent }};
   @define-color accent-dim {{ mix background accent 30% }};
   ```

2. Point the app's own config at `~/.config/ze/current/theme/<name>`. Use `@import` for CSS, `config-file` for ghostty, `source` for hyprlang, or a symlink if the app insists on looking inside its own config directory (like btop does).
3. Add a reload command to `ze_apply_reloads` in `ze/.local/share/ze/lib/apply.sh` if the app does not watch its config file. Most apps take `pkill -SIGUSR2 -x <app>` or a client flag. Guard it so missing apps do nothing.

Run `ze theme set "$(ze theme current)"` to test your new template immediately.

## Pull omarchy's new themes

```sh
ze theme sync
```

`ze theme sync` makes a shallow clone of omarchy's `themes/` directory in `~/.cache/ze/omarchy` and copies themes into your repo. It adds and updates files without deleting yours. Your custom themes, extra wallpapers, and edits stay intact unless omarchy edited the exact same file, in which case the diff flags it so you can decide.

Nothing hits git until you commit. Sync lists what changed, calls out any code files (`hyprland.lua`, `hyprlock.conf`, `ghostty.conf`, `neovim.lua`), and offers to show the diff. Because it pulls straight from omarchy's default branch, reading that diff is your safety check. Once it looks clean, commit it:

```sh
git add -A ze/.local/share/ze/themes && git commit -m "Sync themes from omarchy"
```

What sync skips on purpose:

- Any theme listed in `themes/.sync-ignore` (currently `hackerman`, `flexoki-light`, `lumon`, and `white`). Add a name there to keep a dropped theme from coming back.
- Wallpapers with "omarchy" in the filename, plus `unlock.png` and `preview-unlock.png`.
- `vscode.json`, since this repo does not theme VS Code.
- `preview.*` whenever your theme already has a preview, so your desktop renders stay put.

Sync records the upstream commit it last pulled in `themes/.omarchy-version`.

## Where this set differs from omarchy

- `cyberpunk` pairs omarchy's `hackerman` palette with a cyberpunk wallpaper.
- `gruvbox-light` absorbed `flexoki-light`'s wallpapers and browser colour.
- `catppuccin-latte` absorbed `white`'s wallpapers, with a slightly darkened palette so text stays readable on them.
- `catppuccin` added the `black-hole`, `jake-the-dog`, and `hyprland-kath` wallpapers (the last two with login video) plus the astronaut login screen.
- `rose-pine` added `pixel-sakura` (png and gif) and a login wallpaper.

`lumon` is gone, `post-apocalyptic-hacker` is original to this repo, and `everforest` and `nord` match upstream. The extra wallpapers come from `sddm-astronaut-theme`.
