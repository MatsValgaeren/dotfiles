#!/usr/bin/env bash
# Symlink browser/user.js into every Firefox and LibreWolf profile.
# Safe to re-run: existing links are refreshed, a real user.js is backed up first.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)/user.js"

# Profile roots (each contains a profiles.ini)
roots=(
    "$HOME/.mozilla/firefox"
    "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox"
    "$HOME/.librewolf"
    "${XDG_CONFIG_HOME:-$HOME/.config}/librewolf/librewolf"
    "$HOME/.var/app/io.gitlab.librewolf-community/.librewolf"
    "$HOME/.var/app/io.gitlab.librewolf-community/config/librewolf/librewolf"
    "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox"
    "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox"
)

found=0
for root in "${roots[@]}"; do
    ini="$root/profiles.ini"
    [[ -f "$ini" ]] || continue

    # Flatpak browsers can't see ~/dotfiles, so the link would be broken inside
    # the sandbox. Give the app read-only access to this folder only.
    if [[ "$root" == "$HOME/.var/app/"* ]]; then
        app=${root#"$HOME/.var/app/"}; app=${app%%/*}
        flatpak override --user --filesystem="$(dirname "$src")":ro "$app"
        echo "flatpak: $app can read $(dirname "$src")"
    fi

    # Each [ProfileN] has Path= and IsRelative=; read them in order.
    while IFS='|' read -r path rel; do
        [[ -n "$path" ]] || continue
        if [[ "$rel" == "1" ]]; then dir="$root/$path"; else dir="$path"; fi
        [[ -d "$dir" ]] || continue

        dest="$dir/user.js"
        if [[ -e "$dest" && ! -L "$dest" ]]; then
            mv -v "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
        fi
        ln -sfn "$src" "$dest"
        echo "linked: $dest"
        found=1
    done < <(awk -F= '
        /^\[/      { if (p != "") print p "|" r; p = ""; r = "1" }
        /^Path=/   { p = substr($0, 6) }
        /^IsRelative=/ { r = $2 }
        END        { if (p != "") print p "|" r }
    ' "$ini")
done

[[ $found == 1 ]] || echo "No Firefox or LibreWolf profiles found. Start the browser once, then re-run." >&2
echo "Restart the browser to apply."
