#!/usr/bin/env bash
green='\033[0;32m'
red='\033[0;31m'
bred='\033[1;31m'
cyan='\033[0;36m'
grey='\033[2;37m'
reset="\033[0m"

: ${THEMES_DIR:=/usr/share/sddm/themes}

# SDDM opens one greeter window per screen. Under Hyprland the last window
# mapped takes focus, so the greeter can end up on the portrait screen.
# This moves focus to the greeter window on the screen at 0,0 (the primary).
# Set GREET_FOCUS_MONITOR=DP-2 to pick a screen by name instead.
focus_primary_greeter() {
    command -v hyprctl >/dev/null 2>&1 || return 0
    command -v jq >/dev/null 2>&1 || return 0
    [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || return 0

    local monitors total mon_id mon_name count addr i
    monitors=$(hyprctl monitors -j 2>/dev/null) || return 0
    total=$(jq 'length' <<<"$monitors")
    [ "${total:-0}" -gt 0 ] || return 0

    if [ -n "${GREET_FOCUS_MONITOR:-}" ]; then
        mon_id=$(jq -r --arg name "$GREET_FOCUS_MONITOR" \
            '[.[] | select(.name == $name)][0].id // empty' <<<"$monitors")
    else
        mon_id=$(jq -r '[.[] | select(.x == 0 and .y == 0)][0].id // .[0].id' <<<"$monitors")
    fi
    [ -n "$mon_id" ] || return 0
    mon_name=$(jq -r --argjson id "$mon_id" '.[] | select(.id == $id) | .name' <<<"$monitors")

    # Wait for every screen to get its greeter window before moving focus.
    i=0
    while [ "$i" -lt 40 ]; do
        read -r count addr < <(hyprctl clients -j 2>/dev/null | jq -r --argjson id "$mon_id" '
            [.[] | select((.class // "") | startswith("sddm-greeter"))] as $g
            | "\($g | length) \([$g[] | select(.monitor == $id)][0].address // "")"')
        if [ "${count:-0}" -ge "$total" ]; then
            if [ -n "$addr" ]; then
                hyprctl eval "hl.dispatch(hl.dsp.focus({ window = \"address:$addr\" }))" >/dev/null 2>&1 || true
            fi
            hyprctl eval "hl.dispatch(hl.dsp.focus({ monitor = \"$mon_name\" }))" >/dev/null 2>&1 || true
            return 0
        fi
        sleep 0.25
        i=$((i + 1))
    done
}

greeter_pid=""
cleanup() {
    if [ -n "$greeter_pid" ] && kill -0 "$greeter_pid" 2>/dev/null; then
        kill -TERM "$greeter_pid" 2>/dev/null || true
        wait "$greeter_pid" 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

# Test for debug param ( debug | -debug | -d | --debug )
if [[ "$1" =~ ^(debug|-debug|--debug|-d)$ ]]; then
    QT_IM_MODULE=qtvirtualkeyboard QML2_IMPORT_PATH=./components/ sddm-greeter-qt6 --test-mode --theme . &
    greeter_pid=$!
else
    config_file=$(awk -F '=' '/^ConfigFile=/ {print $2}' metadata.desktop)
    echo -e "${green}Testing Flory theme...${reset}\nLoading config: ${config_file}\nDon't worry about the infinite loading, SDDM won't let you log in while in 'test-mode'."
    QT_IM_MODULE=qtvirtualkeyboard QML2_IMPORT_PATH=./components/ sddm-greeter-qt6 --test-mode --theme . > /dev/null 2>&1 &
    greeter_pid=$!
fi

focus_primary_greeter
wait "$greeter_pid" 2>/dev/null || true
greeter_pid=""

if [ ! -d "${THEMES_DIR}/flory" ]; then
    echo -e "\n${bred}[WARNING]: ${red}theme not installed!${reset}"
    echo -e "Run ${cyan}'./install.sh'${reset} or copy the contents of the theme to ${cyan}'${THEMES_DIR}/flory/'${reset} and set the current theme to ${cyan}'flory'${reset} in ${cyan}'/etc/sddm.conf'${reset}:\n"
    echo -e "    ${grey}# /etc/sddm.conf${reset}"
    echo -e "    [Theme]"
    echo -e "    Current=flory"
fi
