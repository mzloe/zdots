# Terminal, shell, and Neovim

Quick reference for Ghostty, Zsh (`vi` mode + `fzf` + Starship), and Neovim. Everything adapts automatically when you run `ze theme set <name>`.

## Leaving Insert mode (without reaching for Esc)

Two ergonomic ways work right out of the box:

- **Tap physical `Caps Lock` alone** → sends `Esc` everywhere (Neovim, Zsh, Zed, rofi, `ze` pickers). **Hold physical `Caps Lock` + another key** → works as `Ctrl` as usual. Physical *Right Ctrl* stays a plain `Control_R` and never emits `Esc`.
- **Type `jk` quickly in Insert mode** → switches to Normal mode in both Neovim and Zsh.

## Ghostty (keyboard-only navigation)

Ghostty uses `JetBrainsMono Nerd Font` (12pt, ligatures on) with frosted-glass opacity (`0.88`) blurred by Hyprland.

| Key | What happens |
| --- | --- |
| `Ctrl + Shift + O` | Split right |
| `Ctrl + Shift + E` | Split down |
| `Ctrl + Shift + H / J / K / L` | Move focus left, down, up, or right between splits |
| `Ctrl + Shift + Z` | Zoom / unzoom the active split |
| `Ctrl + Shift + W` | Close the active split (or the tab if it is the last split). `Ctrl + D` also closes the shell in that split. |
| `Ctrl + Shift + T` | Open a new tab |
| `Ctrl + Tab` / `Ctrl + Shift + Tab` | Next / previous tab |
| `Ctrl + Shift + Up / Down` | Jump to the previous / next command prompt |
| `Ctrl + Shift + F` | Search scrollback (`Enter` / `Shift + Enter` to step through matches) |
| `Ctrl + Shift + Space` | Enter modal Vim scroll mode (`j`/`k` line, `Ctrl+d`/`Ctrl+u` half-page, `g`/`G` top/bottom, `q` or `Esc` to exit) |
| `Ctrl + Shift + G` | Dump the entire scrollback + visible screen into Neovim inside Ghostty (`write_screen_file:open` via `nvim-ghostty.desktop`) to search (`/`) and yank (`v` → `y`) without a mouse |

## Zsh, Starship, and `fzf`

Zsh runs in `vi` mode (`bindkey -v`) with a thin beam cursor in Insert mode and a block cursor in Normal mode. Starship renders an open 2-line Nerd Font prompt (no pills) that mirrors your active `ze` theme.

### Everyday shell keys

| Key | What happens |
| --- | --- |
| `→` (Right arrow) | Accept the faded inline autosuggestion |
| `Tab` | Open `fzf-tab` fuzzy completion menu with live `bat`/`eza` previews |
| `Ctrl + R` | Fuzzy search command history (`fzf` bottom drawer; works in Insert & Normal modes) |
| `Ctrl + T` | Fuzzy pick files with live `bat` syntax preview (`Ctrl + /` toggles preview) |
| `Alt + C` | Fuzzy `cd` into a subdirectory with live `eza --tree` preview |
| `Esc` / `jk` | Switch from Insert mode to Normal mode (`b`/`w` words, `0`/`$` line ends, `ciw` change word, `dd` clear line) |

### Modern CLI tools & aliases

- `ls`, `ll`, `la`, `lt` — `eza` with Nerd Font icons, directories grouped first, git status (`ll`), and 2-level tree (`lt`).
- `z <part>` / `zi` — `zoxide` smart jump to frequent directories (`zi` opens an interactive `fzf` picker).
- `bat <file>` — syntax-highlighted file viewer (`BAT_THEME=ansi`, follows `ze`). Standard `cat` is left untouched.
- `fd` — fast `.gitignore`-aware file finder powering `fzf`.

## Neovim (Pure Minimal + `which-key`)

Config lives under `nvim/.config/nvim/` (`init.lua` + modular `lua/options.lua`, `lua/keymaps.lua`, `lua/theme.lua`, `lua/plugins.lua`) using Neovim's built-in `vim.pack`. Press `Space` (`<leader>`) and pause ~300ms to see the `which-key` popup at any time.

| Key | What happens |
| --- | --- |
| `Space f f` | `fzf-lua` find files (bottom ivy drawer) |
| `Space f g` | `fzf-lua` live grep across the project (`rg`) |
| `Space f b` | `fzf-lua` open buffers |
| `Space f r` | `fzf-lua` recent files |
| `Space f h` / `Space f k` | `fzf-lua` help tags / keymaps |
| `Space /` | `fzf-lua` search lines in the current file |
| `-` or `Space e` | Open `oil.nvim` (browse, rename, create, or delete files like a normal buffer) |
| `]c` / `[c` | Jump to next / previous git change (`gitsigns`) |
| `Space g p` / `g r` / `g b` | Preview hunk / reset hunk / git blame line |
| `Ctrl + H / J / K / L` | Move between Neovim splits |
| `[b` / `]b` / `Space b d` | Previous buffer / next buffer / close buffer |
| `Space w` / `Space q` | Save file / quit window |
| `Esc` (Normal mode) | Clear search highlight |

When you are ready to grow Neovim into a full IDE later, add a `lua/lsp.lua` module and `require("lsp")` from `init.lua` — the rest of the config stays untouched.
