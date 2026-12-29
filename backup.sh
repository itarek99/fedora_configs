#!/usr/bin/env bash
# Copy the current configs from this machine into the repo.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

while IFS= read -r p; do
  [[ -z $p || $p == \#* ]] && continue
  if [[ ! -e $HOME/$p ]]; then echo "missing, kept old copy: $p"; continue; fi
  mkdir -p "home/$(dirname "$p")"
  if [[ -d $HOME/$p ]]; then
    rsync -a --delete --delete-excluded \
      --exclude 'shaders/cache/' --exclude 'Netflix Sans*' "$HOME/$p/" "home/$p/"
  else
    cp -p "$HOME/$p" "home/$p"
  fi
  echo "copied: $p"
done < files.txt

# GNOME: only the sections worth restoring; skips history, locations and disk serials.
if command -v dconf >/dev/null; then
  dconf dump / | awk '
    /^\[/ {
      keep = ($0 ~ /^\[org\/gnome\/(desktop\/(background|interface|input-sources|screensaver|session|sound|break-reminders\/.*|peripherals\/.*|wm\/.*)|mutter.*|nautilus\/(icon-view|preferences)|settings-daemon\/plugins\/(media-keys.*|power)|shell|shell\/(keybindings|extensions\/.*)|Ptyxis.*|TextEditor|tweaks|terminal\/legacy.*)\]$/)
      if (keep) print (n++ ? "\n" : "") $0
      next
    }
    /^(command-history|welcome-dialog-last-shown-version|storage-main|profiles|queued-pref-category)=/ { next }
    # Zed is deliberately not backed up, including its dock icon.
    /^favorite-apps=/ { gsub(/'\''dev\.zed\.Zed\.desktop'\'', /, ""); gsub(/(, )?'\''dev\.zed\.Zed\.desktop'\''/, "") }
    keep && NF { print }
  ' > gnome/settings.ini
  echo "saved: GNOME settings"
fi


echo; echo "Done. Review with 'git status' and 'git diff', then commit and push."
