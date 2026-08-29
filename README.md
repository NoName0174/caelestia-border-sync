# caelestia-border-sync

## This is not going to be updated, since I use end4-pC now, and I've switched to quicksync.

Syncs your wallpaper colour to Hyprland borders and fastfetch.
Designed for [caelestia-shell](https://github.com/caelestia-dots/shell).

Grabs the `primary` colour from caelestia's `scheme.json` — no
extra colour pipeline needed.

## files

| file | what it does |
|------|-------------|
| `caelestia-border-sync` | the daemon |
| `setup.sh` | interactive installer (asks paths, backs up configs) |

## usage

```sh
chmod +x setup.sh caelestia-border-sync
./setup.sh
caelestia-border-sync
```

The setup script will ask where your caelestia files live and
optionally configure fastfetch and autostart.

Without setup, configure manually:

```sh
mkdir -p ~/.config/caelestia-border-sync
cat > ~/.config/caelestia-border-sync/config <<EOF
WPS=~/.local/state/caelestia/wallpaper/path.txt
SCHEME=~/.local/state/caelestia/scheme.json
EOF

cp caelestia-border-sync ~/.local/bin/
~/.local/bin/caelestia-border-sync
```

## options

```
caelestia-border-sync            daemon mode (loop + wallpaper watch)
caelestia-border-sync --once     run once, no loop
caelestia-border-sync --dry-run  print what would be done
caelestia-border-sync -h         help
```

## how it works

1. Reads wallpaper path from caelestia's state file
2. Gets the `primary` colour from `scheme.json`
3. Applies it to `active_border` / `inactive_border` at runtime
4. Pings the border (4px → 1px)
5. Updates fastfetch if configured
6. Loops, re-applying on wallpaper switch

Fastfetch colour is lightened if it would be invisible against a
dark terminal background.

## requirements

- Hyprland (for `hyprctl eval`)
- caelestia-shell (provides `scheme.json`)
- fastfetch (optional)
