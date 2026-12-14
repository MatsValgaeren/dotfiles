# Setup (Rocky 9/10, sway)

New machine or VM:

```
sudo dnf install -y git
git clone <this repo> ~/dotfiles
~/dotfiles/bootstrap.sh
```

`bootstrap.sh` is safe to re-run. Run single steps with `./bootstrap.sh <step> ...`:

| Step | Does |
|---|---|
| `repos` | EPEL, CRB, COPR atim/lazygit |
| `packages` | dnf packages from `packages/dnf.txt` and `packages/build-deps.txt` |
| `flatpaks` | Flathub apps from `packages/flatpaks.txt` |
| `build` | sway stack from source into /usr/local (`scripts/build-sway-stack.sh`) |
| `fonts` | Hack Nerd Font (waybar) |
| `nvim` | Neovim release tarball into ~/.local |
| `link` | `stow` the configs into ~, Flatpak permissions |

## What's where

- **Install something new:** add it to `packages/dnf.txt` or `packages/flatpaks.txt`.
- **Sway stack versions** (sway, wlroots, swaylock, waybar, fuzzel, mako, grim, slurp, wl-clipboard):
  pinned in `scripts/build-sway-stack.sh`. Change a ref and run `./bootstrap.sh build`.
- **Configs:** sway, waybar, wezterm, nvim, Gromit-MPX
  (`.var/app/net.christianbeier.Gromit-MPX/config/gromit-mpx.cfg`).
- **Settings for one machine only:** `~/.config/sway/local.conf` (gitignored, loaded last).

This repo is public: no tokens, passwords or work-internal paths in it.

## Gromit-MPX (Flatpak)

Runs through Xwayland. Don't give it `GDK_BACKEND=wayland`, or it won't start.
Hotkeys are in the sway config (Mod4+F9 toggles). Draw a rectangle with Ctrl+Shift+drag.
Restart Gromit-MPX after changing its config.

## Browser (Firefox / LibreWolf)

Prefs live in `browser/user.js`, shared by Firefox and LibreWolf.

1. Start the browser once so it creates a profile, then close it
2. `browser/link-user-js.sh` (links `user.js` into every profile; safe to re-run)

To change a pref permanently, edit `browser/user.js` and restart the browser.
Changes made only in `about:config` are overwritten at the next start.

## Nvim

This is my personal config for nvim.

1. Install nvim Pre-built archive from <https://neovim.io/doc/install/>
2. clone this repo in `~/.config/`

## Added Plugins

- knap: writing LaTeX
- toggleterm: easier switching between terminal
- claude-code integration
- LaziGit, requires LazyGit to already be installed (<https://docs.rockylinux.org/10/books/nvchad/additional_software/>)

  ```
  sudo dnf copr enable atim/lazygit -y
  sudo dnf install lazygit
  ```

## Configured Hotkeys

Open Claude: CTRL + ,  
Run Python: SPACE + r + t

# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

Only configs that differ from the app's defaults are tracked. Changed a setting in a new app?
Move its config file into this repo at the same path under `~` and run `./bootstrap.sh link`.
