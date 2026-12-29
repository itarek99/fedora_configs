# Fedora configs

My Fedora Workstation (GNOME) setup.

## Restore after a reinstall

```bash
sudo dnf install -y git
git clone https://github.com/itarek99/fedora_configs.git ~/Documents/fedora_configs
cd ~/Documents/fedora_configs
./install.sh
```

Then log out and back in. To run only some steps:

```bash
./install.sh configs gnome
```

Steps: `packages flatpaks fonts icons configs extensions gnome node shell`.
Any file that gets replaced is first saved in `~/.config-backup-<date>`.

## Backed up configs

| Application | What is saved | Location |
|---|---|---|
| Ghostty | Font, theme, window, keybinds | `~/.config/ghostty/` |
| Starship | Prompt layout and colors | `~/.config/starship.toml` |
| Zsh | History, plugins, nvm loading | `~/.zshrc` |
| Bash | PATH and nvm loading | `~/.bashrc` |
| Git | Name, email, global ignore | `~/.gitconfig`, `~/.config/git/ignore` |
| Zed (Flatpak) | Editor settings | `~/.var/app/dev.zed.Zed/config/zed/settings.json` |
| mpv | Settings, keybinds, scripts, shaders, fonts | `~/.config/mpv/` |
| Claude Code | Settings only | `~/.claude/settings.json` |
| GTK 3 and 4 | Basic GTK settings | `~/.config/gtk-3.0/`, `~/.config/gtk-4.0/` |
| Default apps | Browser, video player, terminal | `~/.config/mimeapps.list`, `~/.config/*xdg-terminals.list` |
| GNOME | Appearance, fonts, windows, dock favorites | `gnome/settings.ini` |
| GNOME extensions | Dash to Dock, Astra Monitor, Net Speed Simplified, Logo Menu, Blur my Shell, App Hider, Vertical App Grid | `gnome/settings.ini` |
| Ptyxis, GNOME Terminal, Text Editor | Fonts, colors, shortcuts | `gnome/settings.ini` |

VS Code is not saved here; it uses its own Settings Sync.

## Install the applications

Install steps can change, so follow the official site for each application.

| Application | Official website |
|---|---|
| Ghostty | https://ghostty.org/docs/install/binary |
| Starship | https://starship.rs/guide/ |
| Zsh | https://www.zsh.org/ |
| zsh-autosuggestions | https://github.com/zsh-users/zsh-autosuggestions |
| zsh-syntax-highlighting | https://github.com/zsh-users/zsh-syntax-highlighting |
| Git | https://git-scm.com/downloads/linux |
| VS Code | https://code.visualstudio.com/docs/setup/linux |
| Zed | https://zed.dev/docs/linux |
| Docker Engine | https://docs.docker.com/engine/install/fedora/ |
| Docker Desktop | https://docs.docker.com/desktop/setup/install/linux/fedora/ |
| DDEV | https://docs.ddev.com/en/stable/users/install/ddev-installation/ |
| nvm (Node.js) | https://github.com/nvm-sh/nvm |
| Google Chrome | https://www.google.com/chrome/ |
| mpv | https://mpv.io/installation/ |
| FFmpeg | https://ffmpeg.org/download.html |
| yt-dlp | https://github.com/yt-dlp/yt-dlp |
| RPM Fusion (media codecs) | https://rpmfusion.org/Configuration |
| Flathub | https://flathub.org/setup/Fedora |
| Extension Manager | https://flathub.org/apps/com.mattjakeman.ExtensionManager |
| GNOME extensions | https://extensions.gnome.org/ |
| JetBrains Mono Nerd Font | https://www.nerdfonts.com/font-downloads |
| Ubuntu Sans | https://fonts.google.com/specimen/Ubuntu+Sans |
| Tela icons | https://github.com/vinceliuice/Tela-icon-theme |

## Update this repo after changing a config

This repo holds copies, so changes on your system don't show up here by
themselves. After changing a config you want to keep, and once more before
reinstalling Fedora, run:

```bash
cd ~/Documents/fedora_configs
./backup.sh                      # copy current configs from the system into this repo
git diff                         # optional: check what changed
git add -A
git commit -m "Update configs"
git push                         # upload to GitHub
```

`backup.sh` copies system → repo. `install.sh` copies repo → system.

If you cloned over HTTPS, set up your SSH key and run this once before pushing:

```bash
git remote set-url origin git@github.com:itarek99/fedora_configs.git
```

### Add something new

| To add | Edit |
|---|---|
| A config file or folder | `files.txt` (path relative to `$HOME`, e.g. `.config/btop`) |
| A dnf package | `packages/dnf.txt` |
| A Flatpak app | `packages/flatpak.txt` |
| A GNOME extension | `packages/gnome-extensions.txt` |

GNOME settings are saved automatically by `backup.sh`. This repo is public, so
never add keys, tokens or passwords.

## Layout

| Path | Contents |
|---|---|
| `home/` | Config files, laid out as in `$HOME` |
| `gnome/settings.ini` | GNOME, dock, extension and terminal settings |
| `packages/` | dnf, Flatpak and GNOME extension lists, plus dnf repos |
| `files.txt` | What `backup.sh` copies |

## Not included (restore by hand)

- SSH keys, app logins and browser profiles. This repo is public.
- Operator Mono (VS Code and Zed) and Netflix Sans, which are commercial fonts.
- VS Code settings and extensions: sign in to Settings Sync with GitHub.
- Docker Desktop: download the RPM from docker.com.
