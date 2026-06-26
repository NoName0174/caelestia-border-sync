#!/usr/bin/env bash
# caelestia-border-sync setup

DAEMON="$(cd "$(dirname "$0")" && pwd)/caelestia-border-sync"

welcome() {
    cat <<'EOF'

  caelestia-border-sync setup
  ===========================
  This will ask for a few paths and install the daemon.
  It won't touch anything without asking first.

EOF
}

prompt() {
    local var="$1" label="$2" default="$3"
    local val
    printf "  %s\n    [%s] " "$label" "$default"
    read -r val
    eval "$var='${val:-$default}'"
}

confirm() {
    local msg="$1" default="$2"
    local prompt_str
    case "$default" in
        y|Y) prompt_str="[Y/n] " ;;
        n|N) prompt_str="[y/N] " ;;
        *) prompt_str="[y/n] " ;;
    esac
    printf "  %s %s" "$msg" "$prompt_str"
    local ans
    read -r ans
    case "${ans:-$default}" in
        y|Y|yes|YES) return 0 ;;
        *) return 1 ;;
    esac
}

write_config() {
    local dir="${XDG_CONFIG_HOME:-$HOME/.config}/caelestia-border-sync"
    mkdir -p "$dir"
    cat > "$dir/config" <<EOF
# caelestia-border-sync config
WPS="$WPS"
SCHEME="$SCHEME"
FASTFETCH="$FASTFETCH"
EOF
    echo "  wrote $dir/config"
}

install_daemon() {
    local dest="$1"
    mkdir -p "$(dirname "$dest")"
    cp "$DAEMON" "$dest"
    chmod +x "$dest"
    echo "  installed → $dest"
}

backup_file() {
    local f="$1"
    [ -f "$f" ] || return
    local bak="$f.$(date +%Y%m%d-%H%M%S).bak"
    cp "$f" "$bak"
    echo "  backed up → $bak"
}

# ── main ──
welcome

echo "  ── daemon install path ──"
prompt DAEMON_DEST "Install daemon to:" "${HOME}/.local/bin/caelestia-border-sync"

echo
echo "  ── caelestia paths ──"
prompt WPS "Wallpaper state file (path.txt):" "${HOME}/.local/state/caelestia/wallpaper/path.txt"
prompt SCHEME "scheme.json (M3 colours):" "${HOME}/.local/state/caelestia/scheme.json"

echo
echo "  ── fastfetch (optional) ──"
if confirm "Configure fastfetch?" y; then
    prompt FASTFETCH "fastfetch config:" "${HOME}/.config/fastfetch/config.jsonc"
    if [ -f "$FASTFETCH" ]; then
        if confirm "  Backup current fastfetch config?" y; then
            backup_file "$FASTFETCH"
        fi
    fi
else
    FASTFETCH=""
fi

echo
echo "  ── autostart ──"
if confirm "Add to autostart?" y; then
    cat <<'EOF'
  Options:
    1) hyprland/execs.lua
    2) hyprland.conf
    3) skip
EOF
    printf "  choice [1]: "
    read -r choice
    case "${choice:-1}" in
        1)
            local lua="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprland/execs.lua"
            [ -f "$lua" ] && echo "exec(\"$DAEMON_DEST\")" >> "$lua" && echo "  added to $lua" || echo "  $lua not found"
            ;;
        2)
            local conf="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprland.conf"
            [ -f "$conf" ] && echo "exec-once = $DAEMON_DEST" >> "$conf" && echo "  added to $conf" || echo "  $conf not found"
            ;;
        3) echo "  skipped" ;;
    esac
fi

echo
echo "  ── installing ──"
write_config
install_daemon "$DAEMON_DEST"

echo
echo "  ── test ──"
"$DAEMON_DEST" --dry-run || echo "  test failed"

echo
cat <<EOF
  ── done ──

  Config:  ${XDG_CONFIG_HOME:-$HOME/.config}/caelestia-border-sync/config
  Daemon:  $DAEMON_DEST

  Run once:  $DAEMON_DEST --once
  Daemon:    $DAEMON_DEST
EOF