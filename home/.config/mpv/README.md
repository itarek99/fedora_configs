# My mpv config (backup)

A full backup of my mpv setup: settings, key bindings, scripts, the ModernZ
on-screen controller (with my own tweaks), shaders and fonts.

Made on 2026-11-28 with **mpv 0.41.0** on Fedora 45 (Wayland).

---

## Restore after reinstalling the OS or mpv

### 1. Install mpv and the tools the scripts use

```bash
sudo dnf install mpv ffmpeg yt-dlp wl-clipboard xclip
```

| Package        | Needed for |
|----------------|------------|
| `mpv`          | the player itself |
| `ffmpeg`       | making GIFs (`mpv-gif.lua`) and downloading web videos |
| `yt-dlp`       | playing YouTube and other web links, and getting playlist titles |
| `wl-clipboard` | copying/pasting timestamps on Wayland (`ctrl+c` / `ctrl+v`) |
| `xclip`        | the same thing on X11 (if you're not on Wayland) |

> If `ffmpeg` isn't found, enable RPM Fusion first:
> https://rpmfusion.org/Configuration

### 2. Copy the config into place

Close mpv first, then run this from inside this folder:

```bash
mkdir -p ~/.config/mpv
cp -r mpv.conf input.conf script-opts scripts fonts shaders ~/.config/mpv/
```

> If `~/.config/mpv` already has files you want to keep, back them up first:
> `mv ~/.config/mpv ~/.config/mpv.old`

### 3. Fonts: nothing to do

All fonts the config uses are in `fonts/`, and mpv loads that folder by
itself, so there's no font install step:

- **Ubuntu Sans** for subtitles, on-screen text, title, time display and seekbar hover
- **JetBrainsMono Nerd Font** for the minimize chevron
- **Netflix Sans** (not used right now; the old subtitle font)
- **modernz-icons** for the control bar icons

### 4. Make the folders for screenshots and GIFs

```bash
mkdir -p ~/Pictures/mpv-screenshots ~/Videos/mpv-gifs
```

### 5. Check it works

```bash
mpv --idle --msg-level=all=error
```

No errors means everything loaded. Then open any video and check that the
controls look right.

The first time you play a video, mpv rebuilds its shader cache
(`~/.config/mpv/shaders/cache`). That's normal, and the cache wasn't backed up
on purpose.

---

## What's in this folder

| Path               | What it is |
|--------------------|------------|
| `mpv.conf`         | main settings: video quality, fonts, on-screen messages, subtitles, screenshots |
| `input.conf`       | my key bindings |
| `script-opts/`     | settings for each script (`modernz.conf` = the control bar) |
| `scripts/`         | Lua scripts (ModernZ, thumbnails, playlist manager, SponsorBlock, GIF maker, …) |
| `fonts/`           | every font the config uses (loaded by mpv, no install needed) |
| `shaders/`         | upscaling shaders (switched with `y`) |
| `LICENSE`          | license of the original config |

---

## My customizations

So I remember what I changed from the defaults.

### Settings files (safe to update scripts, these stay)

**`mpv.conf`**
- On-screen font: `osd-font='Ubuntu Sans Medium'`, size 22
- On-screen messages pushed below the title bar: `osd-margin-y=45`,
  lined up with the title on the left: `osd-margin-x=20`
- OSD text outline 1.2, no shadow, no blur (flat, easier to read on bright video)
- Starts at 50% volume (`volume=50`)
- Subtitles in Ubuntu Sans **Regular (400)**, not bold (`sub-font='Ubuntu Sans'`, `sub-bold=no`)
- Subtitle size 46 (`sub-font-size=46`, was 32)
- Max volume capped at 100% (`volume-max=100`, default was 200)
- Audio boosted by +6 dB (`volume-gain=6`) so 100% is loud enough

**`input.conf`**
- Volume keys (mouse wheel, Up/Down) show just "xx%" **in the center** of the
  screen, size 20, instead of the default top-left message
- Subtitle delay steps are **0.5 s**: `z` = earlier, `Z` = later

**`script-opts/modernz.conf`**
- Title shown in the **top bar**, not above the seekbar
  (`show_window_title=yes`, `show_title=no`), size 22
- Time display size 20, seekbar hover time size 16
- Time display height: `time_codes_height=36` (lines up with the volume icon)
- Hidden buttons: speed, loop, screenshot, pin, info, fullscreen, download
- Button hover hints turned off (`tooltip_hints=no`)
- Chapter markers on the seekbar hidden (`nibbles_top=no`, `nibbles_bottom=no`)
- Chapter title next to the time display hidden (`show_chapter_title=no`)
- Chapter name on seekbar hover hidden (`chapter_fmt=no`)
- No glow on button hover, just grow + color (`hover_effect=size,color`)

### Edits inside `scripts/modernz.lua` (lost if ModernZ is updated)

ModernZ has no settings for these, so they're edits to the script itself.
**If you replace `modernz.lua` with a newer version, these go away** and you'd
have to redo them:

1. **Audio and subtitle buttons moved to the right side** of the control bar
   (in `layouts["modern"]`, search for `moved to right side`).
2. **Top-right window buttons smaller**: `\\fs25` → `\\fs20` in the
   `window_control` style.
3. **Less gap between minimize / maximize / close**: `wc_spacing = 38`
   (default 50) in `window_controls()`.
4. **Minimize icon is a down chevron** from JetBrainsMono Nerd Font, size 42
   (search for `chevron-down`).
5. **Bottom-bar icons closer to the screen edges**: `start_x = 33` (left),
   `end_x = osc_geo.w - 36` (right). Default is 37 on both sides.

---

## Handy keys

| Key | Action |
|-----|--------|
| `space` | play / pause |
| `f`, `Enter` or double-click | fullscreen |
| mouse wheel, `↑` / `↓` | volume ±2 |
| `z` / `Z` | subtitles 0.5 s earlier / later |
| `r` / `R` | move subtitles up / down |
| `x` / `X` | audio 50 ms earlier / later |
| `Shift+g` / `Shift+f` | bigger / smaller subtitles |
| `a` / `A` | next / previous audio track |
| `y` | cycle upscaling shaders |
| `p` | subtitle timing fix on/off |
| `d` | debanding on/off |
| `k` | always on top |
| `c` | cycle audio visualizer |
| `b`, `B`, `ctrl+b` | GIF start, GIF end, make GIF |
| `ctrl+c` / `ctrl+v` | copy timestamp / jump to pasted timestamp |
| `ctrl+S` | type a time to jump to |
| `alt+b` | SponsorBlock on/off |
| `s` | screenshot (saved to `~/Pictures/mpv-screenshots`) |

Full list of mpv's default keys:
https://github.com/mpv-player/mpv/blob/master/etc/input.conf
