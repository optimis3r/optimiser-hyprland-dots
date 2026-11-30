#!/usr/bin/bash
set -eu
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
source "$root/desktop/profile"
[[ -r $config/sounds && $(<"$config/sounds") == enabled ]] || exit 0
case ${1:-} in --volume|--screenshot|--error) ;; *) exit 2 ;; esac
read_profile
# Suppress auto-repeat until volume keys have been quiet for 350 ms.
if [[ $1 == --volume ]]; then
    state="${XDG_RUNTIME_DIR:?}/vesper-volume-cue"
    exec 8>"$state.lock"
    flock -n 8 || exit 0
    read -r uptime _ < /proc/uptime
    ticks=${uptime/./}
    previous=0
    if [[ -r $state ]]; then read -r previous < "$state" || previous=0; fi
    printf '%s\n' "$ticks" > "$state"
    (( 10#$ticks - 10#$previous >= 35 )) || exit 0
    exec 8>&-
fi
exec pw-play "$variant/assets/cue.wav"
