#!/bin/sh
# Preview the Flory SDDM theme in a nested Wayland session.
# Needs: cage, grim, sddm-greeter-qt6. Run it from a Wayland session.
# Usage: ./preview.sh [output.png]
set -eu

out="${1:-/tmp/flory-preview.png}"
theme="$(cd "$(dirname "$0")" && pwd)/theme"
greeter_log="${TMPDIR:-/tmp}/flory-greeter.log"
cage_log="${TMPDIR:-/tmp}/flory-cage.log"
wait_seconds="${PREVIEW_WAIT:-7}"

command -v cage >/dev/null || { echo "cage is not installed"; exit 1; }
command -v grim >/dev/null || { echo "grim is not installed"; exit 1; }

rm -f "$out"

# The greeter runs inside a nested cage session. Cage also starts Xwayland,
# which prints "broken pipe" warnings when the session ends. That is noise,
# not a failure, so cage's output goes to a log file.
cage -- sh -c '
    greeter_log="$1"
    out="$2"
    theme="$3"
    wait_seconds="$4"

    sddm-greeter-qt6 --test-mode --theme "$theme" >"$greeter_log" 2>&1 &
    greeter=$!

    # Give the greeter time to map its window and paint the first frame.
    sleep "$wait_seconds"

    # Take the shot, and retry if grim failed or caught an empty frame.
    i=0
    while [ $i -lt 5 ]; do
        if grim "$out" 2>/dev/null && [ -s "$out" ] \
                && [ "$(wc -c <"$out")" -gt 20000 ]; then
            break
        fi
        sleep 1
        i=$((i + 1))
    done

    # Stop the greeter first so cage can close its client cleanly.
    kill -TERM "$greeter" 2>/dev/null || true
    wait "$greeter" 2>/dev/null || true
' sh "$greeter_log" "$out" "$theme" "$wait_seconds" 2>"$cage_log" || true

if [ -s "$out" ]; then
    echo "wrote $out"
    exit 0
fi

echo "no screenshot taken."
echo "greeter log: $greeter_log"
echo "cage log:    $cage_log"
exit 1
