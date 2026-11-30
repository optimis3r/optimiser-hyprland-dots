#!/usr/bin/bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
mode=${1:-}
case "$mode" in
    --now|--in5|--in10|--win|--area|--active|--swappy|--copy-area) ;;
    *)
        printf 'Usage: %s --now|--in5|--in10|--win|--area|--active|--swappy|--copy-area\n' "$0" >&2
        exit 2
        ;;
esac

stage=$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/vesper-screenshot.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
shot="$stage/screenshot.png"
window_class=

fail() {
    notify-send -a Screenshot -i dialog-information-symbolic "Screenshot failed" "$1"
    exit 1
}

if [[ $mode == --in5 || $mode == --in10 ]]; then
    for ((seconds=${mode#--in}; seconds>0; seconds--)); do
        notify-send -t 1000 -i alarm-symbolic \
            -h string:x-canonical-private-synchronous:shot-notify "Taking screenshot in $seconds s"
        sleep 1
    done
fi

case "$mode" in
    --area|--swappy|--copy-area)
        "$script_dir/../screenshot-region" "$shot" || fail "Could not capture the selected area."
        [[ -s $shot ]] || exit 0
        ;;
    --win|--active)
        window=$(/usr/bin/hyprctl activewindow -j)
        geometry=$(jq -er 'select(.size[0] > 0 and .size[1] > 0) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' <<< "$window") ||
            fail "There is no active window."
        "$script_dir/../capture-frame" -g "$geometry" "$shot" || fail "Could not capture the active window."
        if [[ $mode == --active ]]; then
            window_class=$(jq -r '.class | gsub("[^a-zA-Z0-9._-]"; "_")' <<< "$window")
        fi
        ;;
    *)
        "$script_dir/../capture-frame" "$shot" || fail "Could not capture the desktop."
        ;;
esac

if [[ $mode == --copy-area || $mode == --swappy ]]; then
    /usr/bin/wl-copy --type image/png < "$shot" || fail "Could not copy the screenshot."
fi

"$script_dir/Sounds.sh" --screenshot || true
if [[ $mode == --copy-area ]]; then
    notify-send -a Screenshot "Capture copied" "The selected region is on the clipboard."
    exit 0
fi

if [[ $mode == --swappy ]]; then
    action=$(timeout 10 notify-send -a Screenshot -t 10000 -i camera-photo-symbolic \
        -A edit="Open in Swappy" "Screenshot copied") || true
    if [[ $action == edit ]]; then
        /usr/bin/swappy -f "$shot"
    fi
    exit 0
fi

pictures=$(xdg-user-dir PICTURES 2>/dev/null) || pictures="$HOME/Pictures"
directory="${pictures:-$HOME/Pictures}/Screenshots"
mkdir -p -- "$directory"
destination="$directory/Screenshot_$(date '+%d-%b_%H-%M-%S')${window_class:+_$window_class}_$RANDOM.png"
mv -- "$shot" "$destination"
if [[ $mode != --active ]] && ! /usr/bin/wl-copy --type image/png < "$destination"; then
    notify-send -a Screenshot -i dialog-information-symbolic "Screenshot saved" "The clipboard was unavailable."
    exit 0
fi
action=$(timeout 5 notify-send -a Screenshot -t 10000 -i camera-photo-symbolic \
    -A open=Open -A delete=Delete "Screenshot saved") || true
case "$action" in
    open) xdg-open "$destination" & ;;
    delete) rm -f -- "$destination" ;;
esac
