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
