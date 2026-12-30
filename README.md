# ArchConfiguration (`~/.config`)

Personal Arch Linux desktop configuration tracked in `~/.config` using a whitelist `.gitignore` (everything is ignored by default except the paths explicitly unignored with `!`).

- **Repository:** `git@github.com:KhornVictor/ArchConfiguration.git`
- **Branch:** `Main`
- **HTTPS alternative:** `https://github.com/KhornVictor/ArchConfiguration.git`

## Prerequisites

- `git`
- SSH key configured for GitHub (or use the HTTPS URL above)

## Restore `~/.config`

### Option A: Existing `~/.config` directory (recommended)

On a fresh install, `~/.config` usually already exists with auto-generated app files, so `git clone` into it directly will fail. Initialize Git in place instead:

```bash
# 1. Back up your current ~/.config first
cp -a ~/.config ~/.config.backup

# 2. Initialize the repo and fetch the remote branch
cd ~/.config
git init -b Main
git remote add origin git@github.com:KhornVictor/ArchConfiguration.git
git fetch origin

# 3. Check out tracked files (fails safely if any tracked file already exists)
git checkout -t origin/Main
```

If step 3 reports conflicts with pre-existing files (for example `mimeapps.list`, `user-dirs.dirs`, `gtk-3.0/settings.ini`, or `Code/User/settings.json`) and you want the repo versions after backing them up:

```bash
git checkout -f -t origin/Main
```

### Option B: Fresh system where `~/.config` does not exist yet

```bash
git clone -b Main git@github.com:KhornVictor/ArchConfiguration.git ~/.config
```

## Restore `zsh/` (separate repository)

`zsh/` is tracked as a gitlink (`160000`) pointing to `git@github.com:KhornVictor/zsh.git` without a `.gitmodules` file, so `git clone --recurse-submodules` and `git submodule update` will **not** populate it. Clone it separately:

```bash
rmdir ~/.config/zsh 2>/dev/null || true
git clone git@github.com:KhornVictor/zsh.git ~/.config/zsh
```

Then add this to `~/.zshrc`:

```zsh
MAIN="$HOME/.config/zsh/main.zsh"

if [ -f "$MAIN" ]; then
    source "$MAIN"
fi
```

## Post-Restore Steps

### 1. Recreate XDG user directories

```bash
xdg-user-dirs-update
```

### 2. Restore GNOME keybindings (optional, GNOME only)

```bash
dconf load /org/gnome/settings-daemon/plugins/media-keys/ < ~/.config/gnome-media-keys-backup.dconf
dconf load /org/gnome/mutter/keybindings/ < ~/.config/gnome-mutter-keybindings-backup.dconf
dconf load /org/gnome/shell/keybindings/ < ~/.config/gnome-shell-keybindings-backup.dconf
dconf load /org/gnome/desktop/wm/keybindings/ < ~/.config/gnome-wm-keybindings-backup.dconf
```

### 3. Update hardcoded `/home/victor` paths (if using a different username)

Replace `/home/victor` with your new home directory in:

- `fastfetch/config.jsonc` (logo path)
- `fish/config.fish` (`PATH` entry for `~/.local/bin`)
- `gtk-3.0/bookmarks`

### 4. Themes, icons, fonts, and symlinks

These tracked symlinks expect `/usr/share/themes/adw-gtk3-dark` (e.g., `adw-gtk-theme`):

- `gtk-4.0/assets` -> `/usr/share/themes/adw-gtk3-dark/gtk-4.0/assets`
- `gtk-4.0/gtk-dark.css` -> `/usr/share/themes/adw-gtk3-dark/gtk-4.0/gtk-dark.css`

`gtk-3.0/settings.ini` also references:

- **GTK theme:** `adw-gtk3-dark`
- **Icon theme:** `Yaru-blue-dark`
- **Font:** `Adwaita Sans 11`
- **Cursor theme:** `Bibata-Modern-Classic`

### 5. Desktop session dependencies (Hyprland)

`hypr/startup.lua` sets `QT_QPA_PLATFORMTHEME=qt6ct` and starts:

- `polkit-gnome`
- `gnome-keyring-daemon`
- `xdg-desktop-portal-hyprland` & `xdg-desktop-portal`
- `noctalia`
- `wl-clip-persist`
- `easyeffects`

Install `quickshell` as well if you use `quickshell/hyprquickpaper`.

### 6. Neovim & VS Code

- **Neovim:** `nvim/lua/config/lazy.lua` bootstraps `lazy.nvim` automatically on first launch. Open `nvim` and run `:Lazy restore` if you want plugin versions pinned to `nvim/lazy-lock.json`.
- **VS Code:** Only `Code/User/settings.json` is currently tracked (`.gitignore` also allows `keybindings.json` and `snippets/`). Extensions are not tracked; the settings reference `Monokai Pro (Filter Spectrum)` and `material-icon-theme`.

### 7. Verify script permissions

Git tracks executable bits on the scripts under `hypr/Scripts/` and `quickshell/hyprquickpaper/`, so they should stay executable after checkout.

## What Is Tracked

Defined in `.gitignore`:

| Category | Paths |
| --- | --- |
| Window manager & shell | `hypr/`, `noctalia/`, `quickshell/`, `nwg-displays/`, `nwg-look/` |
| Terminals | `kitty/`, `alacritty/`, `ghostty/`, `wezterm/`, `foot/` |
| Editors | `nvim/`, `helix/`, `Code/User/settings.json` (`keybindings.json`, `snippets/` allowed) |
| Shells & prompts | `zsh/` (separate repo), `fish/`, `starship.toml`, `oh-my-posh/` |
| CLI & system tools | `fastfetch/`, `unifetch/`, `btop/`, `htop/`, `bat/`, `cava/`, `fzf/`, `glow/`, `mpv/`, `yay/`, `easyeffects/`, `rog/` |
| Theming & GTK/Qt | `gtk-3.0/`, `gtk-4.0/`, `qt5ct/`, `qt6ct/`, `kdeglobals`, `xsettingsd/`, `mimeapps.list`, `user-dirs.dirs`, `user-dirs.locale`, `dolphinrc`, `pavucontrol.ini` |
| Browser flags | `brave-flags.conf`, `chrome-flags.conf` (profiles are ignored) |
| GNOME backups | `gnome-media-keys-backup.dconf`, `gnome-mutter-keybindings-backup.dconf`, `gnome-shell-keybindings-backup.dconf`, `gnome-wm-keybindings-backup.dconf` |
| OBS Studio | `obs-studio/basic/profiles/`, `obs-studio/basic/scenes/` (allowed when present) |

## Updating Later

```bash
cd ~/.config
git status
git add -A
git commit -m "Update configs"
git push
```

- Because `.gitignore` ignores `/*` by default, any new top-level file or folder (including `readme.md`) must be whitelisted with `!name` in `.gitignore` before Git will track it.
- Commit and push changes inside `~/.config/zsh` separately, since it is its own Git repository.
