#!/usr/bin/env bash
# Fix the keyboard backlight on Clevo laptops (sold as Clevo, TUXEDO, System76,
# Schenker/XMG, PCSpecialist, Eluktronics and others) and set up colour switching.
#
# Clevo keyboards are lit through Clevo's firmware interface (WMI). The stock
# kernel has no driver for it, so the keyboard stays dark and no backlight
# control appears. This script installs TUXEDO's open-source tuxedo-drivers
# (only the keyboard modules) with DKMS, so they rebuild on kernel updates and
# are signed for Secure Boot. On RGB keyboards it also switches the colour
# without sudo, and installs a copy of itself as the `kbd-color` command.
#
# Fix the backlight:
#   ./hardware/clevo-keyboard-backlight.sh                  detect and fix
#   ./hardware/clevo-keyboard-backlight.sh --check          only report
#   ./hardware/clevo-keyboard-backlight.sh --color purple   fix if needed, set colour
#   ./hardware/clevo-keyboard-backlight.sh --shortcut       Super+K cycles colours
#   ./hardware/clevo-keyboard-backlight.sh --uninstall
#
# Change the colour (after the fix; kbd-color is this script, installed to ~/.local/bin):
#   kbd-color                 pick from a menu
#   kbd-color purple          by name (kbd-color list shows them)
#   kbd-color '#B400FF'       by hex code
#   kbd-color 180 0 255       by R G B numbers 0-255
#   kbd-color next | prev     step through the colours
#   kbd-color current         show the current colour
#   kbd-color restore         reapply your last colour (runs at login)
set -euo pipefail

# ======================= colour switching (no sudo) =======================
# Self-contained, because this file is also installed as ~/.local/bin/kbd-color.

# Order used by next/prev and the menu.
NAMES=(white red orange yellow green teal cyan blue violet purple magenta pink)
declare -A COLORS=(
    [white]="255 255 255"  [red]="255 0 0"       [orange]="255 80 0"
    [yellow]="255 200 0"   [green]="0 255 0"     [teal]="0 255 120"
    [cyan]="0 255 255"     [blue]="0 0 255"      [violet]="120 0 255"
    [purple]="180 0 255"   [magenta]="255 0 255" [pink]="255 0 120"
)
COLOR_STATE="${XDG_CONFIG_HOME:-$HOME/.config}/kbd-color"

color_die() { echo "kbd-color: $*" >&2; exit 1; }
rgb_leds() { ls -d /sys/class/leds/rgb:kbd_backlight* 2>/dev/null || true; }

# Print "R G B" for a name, #hex or numbers; fail if it isn't a colour.
parse_color() {
    local c="${*,,}"
    if [ -n "${COLORS[$c]:-}" ]; then
        echo "${COLORS[$c]}"
    elif [[ "$c" =~ ^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$ ]]; then
        echo "$((16#${BASH_REMATCH[1]})) $((16#${BASH_REMATCH[2]})) $((16#${BASH_REMATCH[3]}))"
    elif [[ "$c" =~ ^([0-9]{1,3})[[:space:],]+([0-9]{1,3})[[:space:],]+([0-9]{1,3})$ ]]; then
        local v
        for v in "${BASH_REMATCH[@]:1}"; do [ "$v" -le 255 ] || return 1; done
        echo "${BASH_REMATCH[1]} ${BASH_REMATCH[2]} ${BASH_REMATCH[3]}"
    else
        return 1
    fi
}

color_name() {
    local n
    for n in "${NAMES[@]}"; do [ "${COLORS[$n]}" = "$1" ] && { echo "$n"; return; }; done
    echo "custom"
}

current_color() { cat "$(rgb_leds | head -1)/multi_intensity"; }

list_colors() {
    local n
    for n in "${NAMES[@]}"; do printf '  %-8s %s\n' "$n" "${COLORS[$n]}"; done
    echo "  ...or any '#RRGGBB' hex code or 'R G B' numbers (0-255)."
}

apply_color() {
    local rgb="$1" led
    [ -n "$(rgb_leds)" ] || color_die "no RGB keyboard backlight found - run clevo-keyboard-backlight.sh first"
    for led in $(rgb_leds); do
        [ -w "$led/multi_intensity" ] \
            || color_die "no permission to change the colour - run clevo-keyboard-backlight.sh first"
        echo "$rgb" > "$led/multi_intensity"
    done
    mkdir -p "$(dirname "$COLOR_STATE")"
    echo "$rgb" > "$COLOR_STATE"
    echo "Keyboard colour: $(color_name "$rgb") ($rgb)"
}

step_color() {
    local cur i n=${#NAMES[@]}
    cur="$(color_name "$(current_color)")"
    for i in "${!NAMES[@]}"; do [ "${NAMES[$i]}" = "$cur" ] && break; done
    [ "${NAMES[$i]}" = "$cur" ] || i=-1
    apply_color "${COLORS[${NAMES[$(( (i + $1 + n) % n ))]}]}"
}

color_menu() {
    local i choice rgb
    echo "Current colour: $(color_name "$(current_color)") ($(current_color))"
    for i in "${!NAMES[@]}"; do printf '  %2d) %-8s %s\n' $((i + 1)) "${NAMES[$i]}" "${COLORS[${NAMES[$i]}]}"; done
    read -r -p "Pick a number, name, #hex or 'R G B' (Enter to keep): " choice
    [ -n "$choice" ] || return 0
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le ${#NAMES[@]} ]; then
        apply_color "${COLORS[${NAMES[$((choice - 1))]}]}"
    else
        rgb="$(parse_color "$choice")" || color_die "unknown colour: $choice"
        apply_color "$rgb"
    fi
}

# kbd-color [menu|next|prev|list|current|restore|COLOUR]
color_main() {
    local rgb
    case "${1:-}" in
        ""|menu)   color_menu ;;
        next)      step_color 1 ;;
        prev)      step_color -1 ;;
        list)      list_colors ;;
        current)   echo "$(color_name "$(current_color)") ($(current_color))" ;;
        restore)   if [ -r "$COLOR_STATE" ] && [ -n "$(rgb_leds)" ]; then
                       apply_color "$(cat "$COLOR_STATE")" >/dev/null || true
                   fi ;;
        -h|--help) sed -n '/^# Change the colour/,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//' ;;
        *)         rgb="$(parse_color "$@")" || { list_colors; color_die "unknown colour: $*"; }
                   apply_color "$rgb" ;;
    esac
}

# Run as 'kbd-color ...', or as 'clevo-keyboard-backlight.sh color ...' etc.
if [ "$(basename "$0")" = kbd-color ]; then
    color_main "$@"; exit
fi
case "${1:-}" in
    color|colour) shift; color_main "$@"; exit ;;
    next|prev|list|current|restore|menu) color_main "$@"; exit ;;
esac

# ======================= driver install and setup =======================
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
. "$REPO_DIR/lib/common.sh"

TUXEDO_VERSION="4.25.2"
TUXEDO_GIT="https://gitlab.com/tuxedocomputers/development/packages/tuxedo-drivers.git"
DKMS_NAME="tuxedo-drivers"
DKMS_SRC="/usr/src/$DKMS_NAME-$TUXEDO_VERSION"
CLEVO_WMI_GUID="ABBC0F6D-8EA1-11D1-00A0-C90629100000"
PERM_RULE="/etc/udev/rules.d/99-kbd-backlight-color.rules"
BOOTDELAY_RULE="/etc/udev/rules.d/99-tuxedo-fix-systemd-led-bootdelay.rules"
SELF="$REPO_DIR/hardware/$(basename "$0")"
KBD_COLOR="$HOME/.local/bin/kbd-color"
AUTOSTART="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/kbd-color.desktop"
DEFAULT_SHORTCUT="<Super>k"

usage() {
    sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'
    cat <<'EOF'

Options:
  --check              Report whether this is a Clevo and if the backlight works
  --color COLOUR       Set the colour: a name (kbd-color list), a hex code like
                       '#B400FF', or 'R G B' numbers 0-255 like '180 0 255'
  --shortcut [KEY]     Add a GNOME shortcut that steps to the next colour
                       (default Super+K; KEY like '<Super><Alt>k')
  --brightness N       Set brightness 0-255
  --uninstall          Remove the driver, kbd-color and the shortcut
  --yes                Don't ask for confirmation
  -h, --help           Show this help

Colour commands also work through this script, e.g.
  ./hardware/clevo-keyboard-backlight.sh color purple
  ./hardware/clevo-keyboard-backlight.sh next
EOF
}

# ---------- detection ----------
is_clevo() { [ -e "/sys/bus/wmi/devices/$CLEVO_WMI_GUID" ]; }
kbd_leds() { ls -d /sys/class/leds/*kbd_backlight* 2>/dev/null || true; }
has_backlight() { [ -n "$(kbd_leds)" ]; }
secure_boot_on() { have mokutil && mokutil --sb-state 2>/dev/null | grep -qi 'enabled'; }
model() { cat /sys/class/dmi/id/product_name 2>/dev/null || echo unknown; }

report() {
    heading "Clevo keyboard backlight check"
    if ! is_clevo; then
        info "Not a Clevo laptop (no Clevo WMI interface). Nothing to do."
        return 2
    fi
    ok "Clevo laptop detected ($(model))"
    if has_backlight; then
        local led
        for led in $(kbd_leds); do
            ok "Backlight: $(basename "$led") brightness $(cat "$led/brightness")/$(cat "$led/max_brightness")$(
                [ -e "$led/multi_intensity" ] && printf ', colour %s' "$(cat "$led/multi_intensity")")"
        done
        if [ -n "$(rgb_leds)" ]; then
            if [ -x "$KBD_COLOR" ] && [ -w "$(rgb_leds | head -1)/multi_intensity" ]; then
                ok "Colour switching: kbd-color is set up"
            else
                info "Colour switching (kbd-color) not set up yet; running the script without --check sets it up"
            fi
        fi
        local missing
        missing="$(missing_kernels | xargs)"
        if [ -n "$missing" ]; then
            warn "Driver not built for kernel(s) $missing - the keyboard stays dark if you boot one from the menu; running the script without --check builds it"
        elif dkms_registered; then
            ok "Driver built for every bootable kernel: $(installed_kernels | xargs)"
        fi
        return 0
    fi
    warn "No keyboard backlight device - the Clevo keyboard driver is missing"
    return 1
}

# Write a sysfs attribute, using sudo only when the file isn't writable.
sysfs_write() {
    if [ -w "$1" ]; then echo "$2" > "$1"; else echo "$2" | sudo tee "$1" >/dev/null; fi
}

# ---------- colour switching ----------
# A udev rule lets this user change colour and brightness without sudo; kbd-color
# does the switching and an autostart entry restores the last colour at login.
setup_color_tools() {
    [ -n "$(rgb_leds)" ] || { info "White-only keyboard: brightness works, colour can't change."; return 0; }
    local group; group="$(id -gn)"
    if ! { grep -qs 'Linux-Engineer' "$PERM_RULE" && grep -qs "chgrp $group " "$PERM_RULE"; }; then
        sudo tee "$PERM_RULE" >/dev/null <<EOF
# Let group '$group' change the keyboard backlight colour and brightness without sudo.
# Added by Linux-Engineer hardware/clevo-keyboard-backlight.sh.
ACTION=="add", SUBSYSTEM=="leds", KERNEL=="rgb:kbd_backlight*", RUN+="/usr/bin/chgrp $group /sys%p/multi_intensity /sys%p/brightness", RUN+="/usr/bin/chmod g+w /sys%p/multi_intensity /sys%p/brightness"
EOF
        sudo udevadm control --reload
        sudo udevadm trigger --action=add --subsystem-match=leds --sysname-match='rgb:kbd_backlight*'
        sudo udevadm settle
    fi

    mkdir -p "$(dirname "$KBD_COLOR")" "$(dirname "$AUTOSTART")"
    install -m755 "$SELF" "$KBD_COLOR"   # same script, run as kbd-color
    cat > "$AUTOSTART" <<EOF
[Desktop Entry]
Type=Application
Name=Keyboard colour
Comment=Restore the keyboard backlight colour chosen with kbd-color
Exec=$KBD_COLOR restore
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF
    ok "kbd-color installed: change colours with 'kbd-color' (menu), 'kbd-color purple' or 'kbd-color next'"
    case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) warn "Open a new terminal so ~/.local/bin is on your PATH" ;; esac
}

# Add a GNOME custom shortcut that runs 'kbd-color next'.
add_shortcut() {
    local key="$1" base=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings
    local path="$base/kbd-color/" list
    have gsettings || { warn "gsettings not found; add a shortcut for '$KBD_COLOR next' in your desktop settings"; return 0; }
    local schema="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$path"
    list="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)"
    if [[ "$list" != *"$path"* ]]; then
        if [[ "$list" == "@as []" || "$list" == "[]" ]]; then list="['$path']"
        else list="${list%]}, '$path']"; fi
        gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$list"
    fi
    gsettings set "$schema" name "Next keyboard colour"
    gsettings set "$schema" command "$KBD_COLOR next"
    gsettings set "$schema" binding "$key"
    ok "Shortcut $key steps to the next keyboard colour (change it in Settings > Keyboard > Custom Shortcuts)"
}

remove_shortcut() {
    have gsettings || return 0
    local path=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/kbd-color/ list
    list="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null)" || return 0
    [[ "$list" == *"$path"* ]] || return 0
    list="${list//\'$path\', /}"; list="${list//, \'$path\'/}"; list="${list//\'$path\'/}"
    [ "$list" = "[]" ] && list="@as []"
    gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$list"
    gsettings reset-recursively "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$path" 2>/dev/null || true
}

# ---------- driver install ----------
install_deps() {
    case "$OS_FAMILY" in
        debian) pkg_install dkms git build-essential "linux-headers-$(uname -r)" ;;
        rhel)   pkg_install dkms git gcc make "kernel-devel-$(uname -r)" \
                    || die "dkms comes from EPEL - enable it (./install.sh --only base) and rerun" ;;
    esac
}

# Kernels you can boot (a /boot/vmlinuz for each), newest first. Includes the
# older fallback kernel in the boot menu, not just the one running now.
installed_kernels() {
    local k
    for k in /lib/modules/*; do
        k="${k##*/}"
        [ -e "/boot/vmlinuz-$k" ] && echo "$k"
    done | sort -rV
}

dkms_registered() {
    have dkms && [ -n "$(dkms status -m "$DKMS_NAME" -v "$TUXEDO_VERSION" 2>/dev/null)" ]
}

kernel_has_driver() {
    dkms status -m "$DKMS_NAME" -v "$TUXEDO_VERSION" -k "$1" 2>/dev/null | grep -q installed
}

# Bootable kernels the driver isn't built for yet (empty if it isn't installed at all).
missing_kernels() {
    local k
    dkms_registered || return 0
    for k in $(installed_kernels); do kernel_has_driver "$k" || echo "$k"; done
}

# Build the driver for every bootable kernel, so the keyboard also lights up if
# you pick an older kernel from the boot menu. New kernels are handled by DKMS.
build_all_kernels() {
    local k
    for k in $(missing_kernels); do
        if [ ! -d "/lib/modules/$k/build" ]; then
            case "$OS_FAMILY" in
                debian) pkg_install "linux-headers-$k" || true ;;
                rhel)   pkg_install "kernel-devel-$k" || true ;;
            esac
        fi
        if [ -d "/lib/modules/$k/build" ]; then
            info "Building the keyboard driver for kernel $k"
            sudo dkms install -m "$DKMS_NAME" -v "$TUXEDO_VERSION" -k "$k"
            ok "Driver built for kernel $k"
        else
            warn "Kernel $k: its headers aren't available, so the keyboard stays dark if you boot it"
        fi
    done
}

install_driver() {
    install_deps
    if dkms_registered; then
        ok "$DKMS_NAME $TUXEDO_VERSION source is already registered with DKMS"
    else
        local tmp
        tmp="$(mktemp -d)"
        info "Downloading tuxedo-drivers v$TUXEDO_VERSION"
        git clone -q --depth 1 --branch "v$TUXEDO_VERSION" "$TUXEDO_GIT" "$tmp/src"

        sudo dkms remove -m "$DKMS_NAME" -v "$TUXEDO_VERSION" --all >/dev/null 2>&1 || true
        sudo rm -rf "$DKMS_SRC"
        sudo cp -r "$tmp/src/src" "$DKMS_SRC"
        sudo tee "$DKMS_SRC/dkms.conf" >/dev/null <<EOF
PACKAGE_NAME="$DKMS_NAME"
PACKAGE_VERSION="$TUXEDO_VERSION"
AUTOINSTALL="yes"
BUILT_MODULE_NAME[0]="tuxedo_compatibility_check"
BUILT_MODULE_LOCATION[0]="tuxedo_compatibility_check"
DEST_MODULE_LOCATION[0]="/updates/dkms"
BUILT_MODULE_NAME[1]="tuxedo_keyboard"
DEST_MODULE_LOCATION[1]="/updates/dkms"
BUILT_MODULE_NAME[2]="clevo_wmi"
DEST_MODULE_LOCATION[2]="/updates/dkms"
BUILT_MODULE_NAME[3]="clevo_acpi"
DEST_MODULE_LOCATION[3]="/updates/dkms"
EOF
        # Upstream workaround: stops a systemd boot delay with several kbd_backlight LEDs.
        sudo install -m644 "$tmp/src/files/usr/lib/udev/rules.d/99-tuxedo-fix-systemd-led-bootdelay.rules" "$BOOTDELAY_RULE"
        sudo udevadm control --reload
        rm -rf "$tmp"

        sudo dkms add -m "$DKMS_NAME" -v "$TUXEDO_VERSION"
    fi
    build_all_kernels    # current kernel and any fallback kernels (about a minute each)
    ok "Driver installed for every bootable kernel; DKMS rebuilds it on kernel updates"

    if secure_boot_on && ! enroll_signing_key; then
        return 0   # reboot needed before the module can load
    fi

    sudo modprobe clevo_wmi 2>/dev/null || true
    has_backlight || sudo modprobe clevo_acpi 2>/dev/null || true
    sleep 1
    if ! has_backlight; then
        fail "The driver loaded but no backlight appeared. Check: sudo dmesg | grep -iE 'tuxedo|clevo'"
        return 1
    fi
    ok "Keyboard backlight device: $(basename "$(kbd_leds | head -1)")"

    # The driver starts at brightness 0; turn it on so the user sees it work.
    local led
    for led in $(kbd_leds); do
        [ "$(cat "$led/brightness")" -gt 0 ] || sysfs_write "$led/brightness" "$(( $(cat "$led/max_brightness") / 2 ))"
    done
}

# Secure Boot only loads modules signed by an enrolled key. DKMS signs with the
# distro's MOK key; enrol it if it isn't already. Returns 1 if a reboot is needed.
enroll_signing_key() {
    local cert
    for cert in /var/lib/shim-signed/mok/MOK.der /var/lib/dkms/mok.pub; do
        [ -r "$cert" ] || continue
        if mokutil --test-key "$cert" 2>&1 | grep -qi 'already enrolled'; then
            ok "Secure Boot: signing key is enrolled"
            return 0
        fi
        warn "Secure Boot: the driver's signing key isn't enrolled yet."
        echo "  Choose a one-time password now. After you reboot, a blue 'MOK management'"
        echo "  screen appears: pick 'Enroll MOK' -> 'Continue' -> 'Yes', type that password,"
        echo "  then reboot. Then run this script again."
        sudo mokutil --import "$cert"
        return 1
    done
    warn "Secure Boot is on but no DKMS signing key was found; the module may be refused."
    return 0
}

uninstall() {
    remove_shortcut
    rm -f "$KBD_COLOR" "$AUTOSTART" "${XDG_CONFIG_HOME:-$HOME/.config}/kbd-color"
    sudo modprobe -r clevo_wmi clevo_acpi tuxedo_keyboard 2>/dev/null || true
    if have dkms; then sudo dkms remove -m "$DKMS_NAME" -v "$TUXEDO_VERSION" --all 2>/dev/null || true; fi
    sudo rm -rf "$DKMS_SRC" "$PERM_RULE" "$BOOTDELAY_RULE"
    sudo udevadm control --reload
    ok "Removed the Clevo keyboard driver, kbd-color and its shortcut"
}

# ---------- main ----------
CHECK_ONLY=0; COLOR=""; BRIGHTNESS=""; SHORTCUT=""; UNINSTALL=0; ASSUME_YES=${ASSUME_YES:-0}
while [ $# -gt 0 ]; do
    case "$1" in
        --check)      CHECK_ONLY=1 ;;
        --color|--colour) COLOR="${2:?--color needs a colour}"; shift ;;
        --shortcut)   if [[ "${2:-}" == \<* ]]; then SHORTCUT="$2"; shift; else SHORTCUT="$DEFAULT_SHORTCUT"; fi ;;
        --brightness) BRIGHTNESS="${2:?--brightness needs a number}"; shift ;;
        --colors|--colours) list_colors; exit 0 ;;
        --uninstall)  UNINSTALL=1 ;;
        --yes|-y)     ASSUME_YES=1 ;;
        -h|--help)    usage; exit 0 ;;
        *)            usage; die "Unknown option: $1" ;;
    esac
    shift
done

if [ -n "$COLOR" ] && ! parse_color "$COLOR" >/dev/null; then
    list_colors; die "Unknown colour: $COLOR"
fi
if [ -n "$BRIGHTNESS" ] && ! [[ "$BRIGHTNESS" =~ ^[0-9]+$ && "$BRIGHTNESS" -le 255 ]]; then
    die "--brightness must be 0-255"
fi
[ "$(id -u)" != 0 ] || die "Run as your normal user; the script uses sudo when needed."

. "$REPO_DIR/lib/preflight.sh"
detect_os

if [ "$UNINSTALL" = 1 ]; then
    confirm "Remove the Clevo keyboard driver?" && uninstall
    exit 0
fi

rc=0; report || rc=$?
[ "$rc" = 2 ] && exit 0            # not a Clevo
[ "$CHECK_ONLY" = 1 ] && exit "$rc"

if [ "$rc" = 1 ]; then
    case "$OS_FAMILY" in
        nixos)
            info "On NixOS add this to /etc/nixos/configuration.nix and run 'sudo nixos-rebuild switch':"
            echo "    hardware.tuxedo-drivers.enable = true;"
            exit 0 ;;
        unsupported) die "Automatic install supports Ubuntu, RHEL and Rocky Linux only." ;;
    esac
    confirm "Install the Clevo keyboard backlight driver (tuxedo-drivers $TUXEDO_VERSION via DKMS)?" || exit 1
    install_driver
    has_backlight || exit 0        # waiting for a Secure Boot reboot
elif [ -n "$(missing_kernels)" ]; then
    # Backlight works, but a fallback kernel in the boot menu has no driver.
    confirm "Build the keyboard driver for the other installed kernels too?" && build_all_kernels
fi

setup_color_tools
[ -z "$COLOR" ] || apply_color "$(parse_color "$COLOR")"
[ -z "$SHORTCUT" ] || add_shortcut "$SHORTCUT"
if [ -n "$BRIGHTNESS" ]; then
    for led in $(kbd_leds); do sysfs_write "$led/brightness" "$BRIGHTNESS"; done
    ok "Brightness set to $BRIGHTNESS"
fi
exit 0
