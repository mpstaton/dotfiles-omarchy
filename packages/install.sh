#!/bin/bash
# Reinstall the programs added on top of stock Omarchy. Safe to run again.

set -uo pipefail
cd "$(dirname "$(readlink -f "$0")")" || exit 1

failed=()
read_list() { sed 's/#.*//' "$1" | xargs -rn1; }

mapfile -t pacman_pkgs < <(read_list pacman.txt)
mapfile -t aur_pkgs < <(read_list aur.txt)

if ((${#pacman_pkgs[@]})); then
  omarchy pkg add "${pacman_pkgs[@]}" || failed+=("pacman.txt")
fi
if ((${#aur_pkgs[@]})); then
  omarchy pkg aur add "${aur_pkgs[@]}" || failed+=("aur.txt")
fi

# These Omarchy installers also do setup beyond the package.
if ! pacman -Q zen-browser-bin &>/dev/null; then
  omarchy install browser zen || failed+=("zen")
fi
if ! pacman -Q tailscale &>/dev/null; then
  omarchy install service tailscale || failed+=("tailscale")
fi

if ! pacman -Q 1password 1password-cli &>/dev/null; then
  omarchy install service 1password || failed+=("1password")
fi

# claude, codex, doppler, gh, node and pnpm. Needs the mise dotfiles stowed first.
if [[ -e ~/.config/mise/config.toml ]]; then
  mise install || failed+=("mise")
else
  failed+=("mise (stow the mise dotfiles, then run this again)")
fi

# Web apps, opened in their own Chromium window.
if [[ ! -e ~/.local/share/applications/Superhuman.desktop ]]; then
  omarchy webapp install Superhuman https://mail.superhuman.com \
    https://superhumanstatic.com/super-funnel/main/public/images/v4/favicons/superhuman-apple-touch-icon.png ||
    failed+=("superhuman")
fi

# Default browser and terminal.
if [[ $(omarchy default browser) != zen ]]; then
  omarchy default browser zen || failed+=("default browser")
fi
if [[ $(omarchy default terminal) != ghostty ]]; then
  omarchy default terminal ghostty || failed+=("default terminal")
fi

if ! pacman -Q rex &>/dev/null; then
  echo "Rex is not installed. Follow https://www.superlogical.com/rex/docs/linux/installation"
fi

if ((${#failed[@]})); then
  printf 'Failed: %s\n' "${failed[@]}" >&2
  exit 1
fi
echo "Done. Sign in to your apps yourself (for example: atuin login, doppler login)."
