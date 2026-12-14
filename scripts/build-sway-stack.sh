#!/usr/bin/env bash
# Build the sway desktop stack from source into /usr/local.
# Rocky doesn't ship these (or ships older versions), so they're pinned here.
#
# Usage:
#   scripts/build-sway-stack.sh              build whatever isn't installed at the pinned version
#   scripts/build-sway-stack.sh mako grim    only these components
#   FORCE=1 scripts/build-sway-stack.sh ...  rebuild even if already installed
#
# Sources are cloned to $SRC (default ~/src/sway-stack). Each installed component
# leaves a stamp in /usr/local/share/sway-stack/ so re-runs skip it.
# To upgrade a component, change its ref below and re-run.
set -euo pipefail

SRC=${SRC:-$HOME/src/sway-stack}
PREFIX=/usr/local
STAMPS=$PREFIX/share/sway-stack
export PKG_CONFIG_PATH=$PREFIX/lib64/pkgconfig:$PREFIX/share/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}

# name | git URL | tag or commit | extra meson options
# Order matters: libinput -> wlroots -> sway.
STACK=(
  "libinput|https://gitlab.freedesktop.org/libinput/libinput.git|1.21.0|-Dtests=false -Ddebug-gui=false -Ddocumentation=false"
  "wlroots|https://gitlab.freedesktop.org/wlroots/wlroots.git|0.16.0|-Dexamples=false"
  "sway|https://github.com/swaywm/sway.git|1.8|"
  "swaylock|https://github.com/swaywm/swaylock.git|701a352e7eb03f5daf4252ea0a0f7aa437819b71|"
  "waybar|https://github.com/Alexays/Waybar.git|0.9.24|-Dexperimental=false"
  "fuzzel|https://codeberg.org/dnkl/fuzzel.git|1.12.0|-Dpng-backend=libpng -Dsvg-backend=nanosvg"
  "mako|https://github.com/emersion/mako.git|d87aa6fe266f76248784eb024db9ae8584ea4a86|-Dfish-completions=false -Dzsh-completions=false"
  "grim|https://gitlab.freedesktop.org/emersion/grim.git|155adb11572f0d3d9825935b5802a329c4be1f46|-Dfish-completions=false"
  "slurp|https://github.com/emersion/slurp.git|v1.5.0|"
  "wl-clipboard|https://github.com/bugaevc/wl-clipboard.git|v2.2.1|"
)

wanted() {  # no args given = everything
  [ ${#ONLY[@]} -eq 0 ] && return 0
  local n; for n in "${ONLY[@]}"; do [ "$n" = "$1" ] && return 0; done; return 1
}

build() {
  local name=$1 url=$2 ref=$3 opts=$4 dir=$SRC/$1 stamp=$STAMPS/$1
  wanted "$name" || return 0

  if [ "${FORCE:-0}" != 1 ] && [ "$(cat "$stamp" 2>/dev/null)" = "$ref" ]; then
    echo "-- $name $ref already installed"; return 0
  fi
  # Newer Rocky releases ship a recent enough libinput; only build it when needed.
  if [ "$name" = libinput ] && [ "${FORCE:-0}" != 1 ] && PKG_CONFIG_PATH= pkg-config --atleast-version=1.21.0 libinput 2>/dev/null; then
    echo "-- libinput: system version is new enough, skipping"; return 0
  fi

  echo "==> $name $ref"
  [ -d "$dir/.git" ] || git clone "$url" "$dir"
  git -C "$dir" fetch --tags origin
  git -C "$dir" -c advice.detachedHead=false checkout --force "$ref"

  # shellcheck disable=SC2086  # $opts is a list of options
  meson setup "$dir/build" "$dir" --wipe --prefix="$PREFIX" --buildtype=release $opts \
    || meson setup "$dir/build" "$dir" --prefix="$PREFIX" --buildtype=release $opts
  ninja -C "$dir/build"
  sudo ninja -C "$dir/build" install
  echo "$ref" | sudo tee "$stamp" >/dev/null
}

ONLY=("$@")
mkdir -p "$SRC"
sudo mkdir -p "$STAMPS"
for entry in "${STACK[@]}"; do
  IFS='|' read -r name url ref opts <<<"$entry"
  build "$name" "$url" "$ref" "$opts"
done

# Display managers (GDM/SDDM) only look in /usr/share for sessions.
if [ -f "$PREFIX/share/wayland-sessions/sway.desktop" ] && [ ! -e /usr/share/wayland-sessions/sway.desktop ]; then
  sudo install -Dm644 "$PREFIX/share/wayland-sessions/sway.desktop" /usr/share/wayland-sessions/sway.desktop
  echo "-- added sway to the login screen"
fi
