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

## Save changes

```bash
./backup.sh
git add -A && git commit -m "Update configs" && git push
```

To track another config, add its path to `files.txt`.

## Layout

| Path | Contents |
|---|---|
| `home/` | Config files, laid out as in `$HOME` |
| `gnome/settings.ini` | GNOME, dock, extension and terminal settings |
| `packages/` | dnf, Flatpak and GNOME extension lists, plus dnf repos |
| `files.txt` | What `backup.sh` copies |

Edit the lists in `packages/` by hand.

## Not included (restore by hand)

- SSH keys, app logins and browser profiles. This repo is public.
- Operator Mono (VS Code and Zed) and Netflix Sans, which are commercial fonts.
- VS Code settings and extensions: sign in to Settings Sync with GitHub.
- Docker Desktop: download the RPM from docker.com.
