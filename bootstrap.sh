#!/usr/bin/env bash
# Set up a Rocky 9/10 machine (or VM) with this setup. Safe to re-run.
#
# Usage:
#   ./bootstrap.sh            all steps
#   ./bootstrap.sh link       only some steps; see STEPS below
#
# Steps: repos packages flatpaks build fonts nvim link
set -euo pipefail

DOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
STEPS=(repos packages flatpaks build fonts nvim link)
NVIM_VERSION=v0.12.5   # pinned to match the work machine; bump and re-run `./bootstrap.sh nvim`

. /etc/os-release
EL=${VERSION_ID%%.*}

say()  { printf '\n==> %s\n' "$*"; }
list() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^[[:space:]]*$/d' "$1"; }

dnf_install() {  # installs what's available, skips what this Rocky version lacks
  if dnf install --help 2>/dev/null | grep -q -- --skip-unavailable; then
    sudo dnf install -y --skip-unavailable "$@"
  else
    sudo dnf install -y --setopt=strict=0 "$@"
  fi
}

step_repos() {
  say "Repositories (EPEL, CRB, COPR lazygit)"
  sudo dnf install -y epel-release dnf-plugins-core
  sudo dnf config-manager --set-enabled crb
  sudo dnf copr enable -y atim/lazygit || echo "!! COPR atim/lazygit unavailable for EL$EL; lazygit will be skipped"
}

step_packages() {
  say "dnf packages"
  # shellcheck disable=SC2046
  dnf_install $(list "$DOT/packages/dnf.txt") $(list "$DOT/packages/build-deps.txt")
}

step_flatpaks() {
  say "Flatpak apps"
  sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  # shellcheck disable=SC2046
  sudo flatpak install -y --noninteractive flathub $(list "$DOT/packages/flatpaks.txt")
}

step_build() {
  say "Sway stack from source"
  "$DOT/scripts/build-sway-stack.sh"
}

step_fonts() {
  say "Fonts"
  if fc-list : family | grep -q 'Hack Nerd Font'; then
    echo "-- Hack Nerd Font already installed"
  else
    mkdir -p ~/.local/share/fonts/HackNerdFont
    curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.tar.xz \
      | tar -xJ -C ~/.local/share/fonts/HackNerdFont
    fc-cache -f ~/.local/share/fonts
  fi
}

step_nvim() {
  say "Neovim $NVIM_VERSION"
  if command -v nvim >/dev/null && nvim --version | head -1 | grep -q "${NVIM_VERSION#v}"; then
    echo "-- already installed"; return
  fi
  rm -rf ~/.local/share/nvim-linux-x86_64
  curl -fL "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-x86_64.tar.gz" \
    | tar -xz -C ~/.local/share
  mkdir -p ~/.local/bin
  ln -sfn ~/.local/share/nvim-linux-x86_64/bin/nvim ~/.local/bin/nvim
}

step_link() {
  say "Linking dotfiles with stow"
  # These folders also hold app state, so they must be real folders with only
  # the tracked files linked inside (otherwise stow links the whole folder).
  mkdir -p ~/.config ~/.config/vifm ~/.config/btop ~/.config/htop \
           ~/.var/app/net.christianbeier.Gromit-MPX/config
  # Machine-only sway settings (gitignored), included at the end of the sway config.
  [ -e "$DOT/.config/sway/local.conf" ] || printf '# Settings for this machine only (not in git).\n' > "$DOT/.config/sway/local.conf"

  if ! stow --dir="$DOT" --target="$HOME" --restow -v .; then
    cat <<'EOF'
!! stow found existing files in the way (listed above).
   Either move them away and re-run, or adopt them into the repo and compare:
     stow --dir=~/dotfiles --target=~ --adopt . && git -C ~/dotfiles diff
   (git -C ~/dotfiles checkout -- <file> restores the repo version)
EOF
    return 1
  fi

  # Gromit-MPX's config is a symlink into ~/dotfiles; let the sandbox read it.
  # Don't add GDK_BACKEND=wayland here: Gromit-MPX only works through Xwayland.
  if flatpak info net.christianbeier.Gromit-MPX >/dev/null 2>&1; then
    flatpak override --user --filesystem="$DOT":ro net.christianbeier.Gromit-MPX
  fi

  echo "-- Browser prefs: start Firefox once, close it, then run $DOT/browser/link-user-js.sh"
}

steps=("$@"); [ ${#steps[@]} -eq 0 ] && steps=("${STEPS[@]}")
for s in "${steps[@]}"; do
  declare -F "step_$s" >/dev/null || { echo "Unknown step: $s (steps: ${STEPS[*]})"; exit 2; }
  "step_$s"
done
say "Done. Log out and pick 'Sway' on the login screen."
