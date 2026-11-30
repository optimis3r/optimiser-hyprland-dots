#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf '%s\n' 'Usage: bash install.sh [--theme PROFILE] [--no-sddm] [--user-only]' \
        'Profiles: vesper, infernum, sanguine, overgrowth, icarus' \
        '  --no-sddm    Install the desktop without changing the login manager.' \
        '  --user-only  Copy the rice and configure Hyprland without sudo or package installation.'
}

fail() {
    printf 'Vesper: %s\n' "$1" >&2
    exit 1
}

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$root/desktop/profile"

requested_theme=
with_sddm=1
user_only=0
while (( $# )); do
    case "$1" in
        --theme)
            [[ ${2:-} ]] || fail 'Pass a profile name after --theme.'
            requested_theme=$2
            profile_directory "$requested_theme" >/dev/null || fail "Unknown profile: $requested_theme"
            shift
            ;;
        --no-sddm) with_sddm=0 ;;
        --user-only) user_only=1 ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; fail "Unknown option: $1" ;;
    esac
    shift
done

(( EUID != 0 )) || fail 'Run as your desktop user. The installer will use sudo for system changes.'
for profile in "${themes[@]}"; do
    [[ -s $root/shell/lockscreens/$profile.jpg ]] || fail "Missing lock artwork for $profile. Download the complete repository."
    [[ -r $(wallpaper_path "$profile") ]] || fail "Missing wallpaper for $profile. Download the complete repository."
done

if (( ! user_only )); then
    command -v pacman >/dev/null || fail 'Package installation requires Arch Linux.'
    command -v sudo >/dev/null || fail 'Install and configure sudo for your desktop user first.'
    if (( with_sddm )); then
        manager=$(systemctl show display-manager.service --property=Id --value 2>/dev/null || true)
        if [[ -n $manager && $manager != display-manager.service && $manager != sddm.service ]]; then
            printf 'Keeping the existing login manager (%s).\n' "$manager"
            with_sddm=0
        fi
    fi

    packages=(
        hyprland hyprlock hypridle hyprcursor hyprpolkitagent hyprsunset
        awww quickshell waybar rofi rofi-calc swaync kitty thunar fastfetch btop
        grim slurp swappy wl-clipboard cliphist imagemagick xdg-user-dirs
        pipewire pipewire-pulse wireplumber pavucontrol playerctl alsa-utils
        brightnessctl sound-theme-freedesktop mpv upower libnotify
        networkmanager nm-connection-editor network-manager-applet blueman
        xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
        ttf-jetbrains-mono-nerd gnu-free-fonts noto-fonts adwaita-fonts
        kconfig gsettings-desktop-schemas python python-gobject libnm jq psmisc
        gcc pkgconf gtk3 gtk4 gtk-layer-shell wayland wayland-protocols libpng glib2
    )
    if (( with_sddm )); then
        packages+=(sddm qt6-svg)
    fi
    version=$(pacman -Q hyprland 2>/dev/null || true)
    if [[ $(vercmp "${version#* }" 0.57.0) == -1 ]] || ! pacman -Q "${packages[@]}" >/dev/null 2>&1; then
        sudo pacman -Syu --needed -- "${packages[@]}"
    fi
    version=$(pacman -Q hyprland)
    [[ $(vercmp "${version#* }" 0.57.0) != -1 ]] || fail 'Vesper requires Hyprland 0.57 or newer.'
fi

data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/vesper"
hypr_dir="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
mkdir -p -- "$data_dir" "$hypr_dir" "$config"
if [[ $(realpath -- "$data_dir") != "$root" ]]; then
    files=(install.sh README.md assets bin cursor desktop gtk hyprland.lua
        hyprlock.conf icons kitty rofi sddm shell swaync themes waybar wlogout)
    tar --exclude=previews -C "$root" -cf - -- "${files[@]}" |
        tar --no-same-owner -C "$data_dir" -xf -
fi

theme=vesper
if [[ -r $config/theme ]]; then
    read -r theme < "$config/theme" || true
    profile_directory "$theme" >/dev/null || theme=vesper
fi
theme=${requested_theme:-$theme}
if [[ -n $requested_theme || ! -e $config/theme ]]; then
    printf '%s\n' "$theme" > "$config/theme"
fi
if [[ ! -e $config/online_music.list ]]; then
    install -m 644 -- "$data_dir/desktop/online_music.list" "$config/online_music.list"
fi

loader="$hypr_dir/hyprland.lua"
pending=$(mktemp "$hypr_dir/.vesper-loader.XXXXXXXX")
trap 'rm -f -- "$pending"' EXIT
cat > "$pending" <<'LUA'
local data = os.getenv("XDG_DATA_HOME") or os.getenv("HOME") .. "/.local/share"
assert(loadfile(data .. "/vesper/hyprland.lua"))()
LUA
if [[ ! -f $loader ]] || ! cmp -s -- "$pending" "$loader"; then
    if [[ -e $loader || -L $loader ]]; then
        backup=$(mktemp -d "$hypr_dir/vesper-backup.XXXXXXXX")
        cp -a -- "$loader" "$backup/"
        printf 'Previous Hyprland configuration backed up to %s\n' "$backup"
    fi
    mv -fT -- "$pending" "$loader"
fi

if (( ! user_only )); then
    if ! systemctl is-enabled --quiet NetworkManager.service; then
        other_network_manager=
        for unit in systemd-networkd.service iwd.service connman.service dhcpcd.service; do
            if systemctl is-enabled --quiet "$unit" || systemctl is-active --quiet "$unit"; then
                other_network_manager=$unit
                break
            fi
        done
        if [[ -n $other_network_manager ]]; then
            printf 'Keeping %s. The network panel requires an active NetworkManager service.\n' "$other_network_manager"
        else
            sudo systemctl enable NetworkManager.service
        fi
    fi
    if ! systemctl is-enabled --quiet bluetooth.service; then
        sudo systemctl enable bluetooth.service
    fi
    if (( with_sddm )); then
        sudo "$data_dir/bin/install-sddm-theme" "$theme"
        sudo systemctl enable sddm.service
    fi
fi

printf 'Vesper installed in %s with the %s profile. Log into Hyprland to apply it.\n' "$data_dir" "$theme"
