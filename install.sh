#!/usr/bin/env bash
# Restore this setup on a fresh Fedora Workstation. Safe to run again.
# Usage: ./install.sh [step...]     (no arguments = every step)
set -uo pipefail
cd "$(dirname "$(readlink -f "$0")")" || exit 1

STEPS=(packages flatpaks fonts icons configs extensions gnome node shell)
failed=()
list() { grep -vE '^\s*(#|$)' "$1"; }

step_packages() {
  local v rc=0; v=$(rpm -E %fedora)
  sudo dnf install -y \
    "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$v.noarch.rpm" \
    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$v.noarch.rpm" || rc=1
  sudo dnf install -y dnf5-plugins || rc=1
  local c
  for c in atim/starship scottames/ghostty monkeygold/nautilus-open-any-terminal; do
    sudo dnf copr enable -y "$c" || rc=1
  done
  sudo cp packages/repos/*.repo /etc/yum.repos.d/ || rc=1
  # Fedora ships ffmpeg-free, which conflicts with the full ffmpeg.
  if rpm -q ffmpeg-free >/dev/null 2>&1; then
    sudo dnf swap -y ffmpeg-free ffmpeg --allowerasing || rc=1
  fi
  local pkgs; mapfile -t pkgs < <(list packages/dnf.txt)
  sudo dnf install -y --allowerasing --skip-unavailable "${pkgs[@]}" || rc=1
  rpm -q google-chrome-stable >/dev/null 2>&1 || sudo dnf install -y \
    https://dl.google.com/linux/direct/google-chrome-stable_current_x86_64.rpm || rc=1
  # amdgpu_top is not in the Fedora repos; take the RPM from its latest release.
  if ! rpm -q amdgpu_top >/dev/null 2>&1; then
    local url
    url=$(curl -fsSL --retry 3 --retry-all-errors https://api.github.com/repos/Umio-Yasuno/amdgpu_top/releases/latest |
      grep -oE "https://[^\"]*$(uname -m)\.rpm" | head -1)
    { [[ -n $url ]] && sudo dnf install -y "$url"; } || rc=1
  fi
  if rpm -q docker-ce >/dev/null 2>&1; then
    sudo systemctl enable --now docker && sudo usermod -aG docker "$USER" || rc=1
  fi
  return $rc
}

step_flatpaks() {
  local apps; mapfile -t apps < <(list packages/flatpak.txt)
  sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo &&
    sudo flatpak install -y flathub "${apps[@]}"
}

step_fonts() {
  local d=$HOME/.local/share/fonts t rc=0; mkdir -p "$d"
  if ! compgen -G "$d/JetBrainsMonoNerdFont*" >/dev/null; then
    t=$(mktemp -d)
    curl -fL --retry 3 --retry-all-errors -o "$t/f.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz &&
      tar -xJf "$t/f.tar.xz" -C "$t" && cp "$t"/*.ttf "$d/" || rc=1
    rm -rf "$t"
  fi
  if ! compgen -G "$d/UbuntuSans*" >/dev/null; then
    local base=https://raw.githubusercontent.com/google/fonts/main/ufl/ubuntusans
    curl -fL --retry 3 --retry-all-errors -o "$d/UbuntuSans.ttf" "$base/UbuntuSans%5Bwdth,wght%5D.ttf" || rc=1
    curl -fL --retry 3 --retry-all-errors -o "$d/UbuntuSans-Italic.ttf" "$base/UbuntuSans-Italic%5Bwdth,wght%5D.ttf" || rc=1
  fi
  compgen -G "$d/OperatorMono*" >/dev/null ||
    echo "NOTE: Operator Mono is a paid font; copy it into $d yourself."
  fc-cache -f || rc=1
  return $rc
}

step_icons() {
  [[ -d $HOME/.local/share/icons/Tela-dark ]] && return 0
  local t rc=0; t=$(mktemp -d)
  git clone --depth 1 https://github.com/vinceliuice/Tela-icon-theme "$t/tela" &&
    bash "$t/tela/install.sh" || rc=1
  rm -rf "$t"
  return $rc
}

step_configs() {
  local bak f rc=0
  bak=$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)
  while IFS= read -r -d '' f; do
    f=${f#home/}
    cmp -s "home/$f" "$HOME/$f" && continue
    if [[ -e $HOME/$f ]]; then
      mkdir -p "$bak/$(dirname "$f")" && cp -p "$HOME/$f" "$bak/$f" || { rc=1; continue; }
    fi
    mkdir -p "$HOME/$(dirname "$f")" && cp -p "home/$f" "$HOME/$f" || { rc=1; continue; }
    echo "restored: ~/$f"
  done < <(find home -type f -print0)
  [[ -d $bak ]] && echo "Replaced files were saved in $bak"
  return $rc
}

step_extensions() {
  local v u url t rc=0
  v=$(gnome-shell --version | grep -oE '[0-9]+' | head -1); t=$(mktemp -d)
  while IFS= read -r u; do
    [[ -d $HOME/.local/share/gnome-shell/extensions/$u ]] && continue
    url=$(curl -fsS --retry 3 --retry-all-errors "https://extensions.gnome.org/extension-info/?uuid=$u&shell_version=$v" |
      sed -nE 's/.*"download_url": *"([^"]+)".*/\1/p')
    if [[ -z $url ]]; then echo "no build of $u for GNOME $v"; rc=1; continue; fi
    curl -fsSL --retry 3 --retry-all-errors -o "$t/e.zip" "https://extensions.gnome.org$url" &&
      gnome-extensions install --force "$t/e.zip" && echo "installed: $u" || rc=1
  done < <(list packages/gnome-extensions.txt)
  rm -rf "$t"
  return $rc
}

step_gnome() { dconf load / < gnome/settings.ini; }

step_node() {
  export NVM_DIR=$HOME/.nvm
  if [[ ! -s $NVM_DIR/nvm.sh ]]; then
    git clone https://github.com/nvm-sh/nvm.git "$NVM_DIR" &&
      git -C "$NVM_DIR" checkout -q "$(git -C "$NVM_DIR" describe --abbrev=0 --tags --match 'v[0-9]*')" || return 1
  fi
  ( set +u; . "$NVM_DIR/nvm.sh" --no-use; nvm install 24 && nvm alias default 24 )
}

step_shell() {
  [[ $(getent passwd "$USER" | cut -d: -f7) == */zsh ]] || sudo usermod -s /usr/bin/zsh "$USER"
}

(( $# )) || set -- "${STEPS[@]}"
for s in "$@"; do
  if ! declare -F "step_$s" >/dev/null; then
    echo "Unknown step '$s'. Steps: ${STEPS[*]}"; exit 2
  fi
done
for s in "$@"; do
  echo; echo "==> $s"
  "step_$s" || failed+=("$s")
done
echo
if (( ${#failed[@]} )); then
  echo "Finished with problems in: ${failed[*]}"
  echo "Scroll up for the errors, then retry with: ./install.sh ${failed[*]}"
  exit 1
fi
echo "All done. Log out and back in to load the shell, extensions and docker group."
