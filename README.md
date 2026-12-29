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

`./install.sh` does all of this. To install only the applications, without
touching any config:

```bash
./install.sh packages flatpaks node
```

To install them one at a time instead, run these from the repo folder.

**Ghostty, Starship, Zsh**

```bash
sudo dnf install -y dnf5-plugins
sudo dnf copr enable -y scottames/ghostty
sudo dnf copr enable -y atim/starship
sudo dnf install -y ghostty starship zsh zsh-autosuggestions zsh-syntax-highlighting
sudo usermod -s /usr/bin/zsh "$USER"
```

**VS Code**

```bash
sudo cp packages/repos/vscode.repo /etc/yum.repos.d/
sudo dnf install -y code
```

**Docker and DDEV**

```bash
sudo cp packages/repos/docker-ce.repo packages/repos/ddev.repo /etc/yum.repos.d/
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin ddev
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"   # log out and back in afterwards
```

**Node.js 24 (through nvm)**

```bash
./install.sh node
```

**Google Chrome**

```bash
sudo dnf install -y https://dl.google.com/linux/direct/google-chrome-stable_current_x86_64.rpm
```

**Zed and Extension Manager (Flatpak)**

```bash
./install.sh flatpaks
```

**mpv and the tools its scripts use** (needs RPM Fusion)

```bash
sudo dnf install -y \
  https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
  https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
sudo dnf install -y --allowerasing mpv ffmpeg yt-dlp wl-clipboard xclip
```

**Fonts, icons and GNOME extensions**

```bash
./install.sh fonts icons extensions
```

The full package list is in `packages/dnf.txt`. After installing, restore the
settings with `./install.sh configs gnome`.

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
