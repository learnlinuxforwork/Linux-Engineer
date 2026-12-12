#!/usr/bin/env bash
# Fix the keyboard backlight on Clevo laptops (sold as Clevo, TUXEDO, System76,
# Schenker/XMG, PCSpecialist, Eluktronics and others) and set up colour switching.
#
# Clevo keyboards are lit through Clevo's firmware interface (WMI). The stock
# kernel has no driver for it, so the keyboard stays dark and no backlight
# control appears. This script installs TUXEDO's open-source tuxedo-drivers
# (only the keyboard modules) with DKMS, so they rebuild on kernel updates and
# are signed for Secure Boot. On RGB keyboards it also installs `kbd-color`,
# which changes the colour without sudo and restores it at login.
#
#   ./hardware/clevo-keyboard-backlight.sh                  detect and fix
#   ./hardware/clevo-keyboard-backlight.sh --check          only report
#   ./hardware/clevo-keyboard-backlight.sh --color purple   fix if needed, set colour
#   ./hardware/clevo-keyboard-backlight.sh --shortcut       Super+K cycles colours
#   ./hardware/clevo-keyboard-backlight.sh --uninstall
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
. "$REPO_DIR/lib/common.sh"

TUXEDO_VERSION="4.25.2"
TUXEDO_GIT="https://gitlab.com/tuxedocomputers/development/packages/tuxedo-drivers.git"
DKMS_NAME="tuxedo-drivers"
DKMS_SRC="/usr/src/$DKMS_NAME-$TUXEDO_VERSION"
CLEVO_WMI_GUID="ABBC0F6D-8EA1-11D1-00A0-C90629100000"
PERM_RULE="/etc/udev/rules.d/99-kbd-backlight-color.rules"
BOOTDELAY_RULE="/etc/udev/rules.d/99-tuxedo-fix-systemd-led-bootdelay.rules"
KBD_COLOR_SRC="$REPO_DIR/hardware/kbd-color"
KBD_COLOR="$HOME/.local/bin/kbd-color"
AUTOSTART="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/kbd-color.desktop"
DEFAULT_SHORTCUT="<Super>k"

usage() {
    sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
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

After setup, change colours any time (no sudo):
  kbd-color            menu        kbd-color purple     by name
  kbd-color next|prev  cycle       kbd-color '#00FF80'  by hex
EOF
}

# ---------- detection ----------
is_clevo() { [ -e "/sys/bus/wmi/devices/$CLEVO_WMI_GUID" ]; }
kbd_leds() { ls -d /sys/class/leds/*kbd_backlight* 2>/dev/null || true; }
rgb_leds() { ls -d /sys/class/leds/rgb:kbd_backlight* 2>/dev/null || true; }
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
    install -m755 "$KBD_COLOR_SRC" "$KBD_COLOR"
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

dkms_installed() {
    have dkms && dkms status -m "$DKMS_NAME" -v "$TUXEDO_VERSION" -k "$(uname -r)" 2>/dev/null | grep -q installed
}

install_driver() {
    install_deps
    if dkms_installed; then
        ok "$DKMS_NAME $TUXEDO_VERSION already built for $(uname -r)"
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

        info "Building the keyboard driver (takes a minute)"
        sudo dkms add -m "$DKMS_NAME" -v "$TUXEDO_VERSION"
        sudo dkms install -m "$DKMS_NAME" -v "$TUXEDO_VERSION"
        ok "Driver installed; it rebuilds itself on kernel updates"
    fi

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
        --colors|--colours) "$KBD_COLOR_SRC" list; exit 0 ;;
        --uninstall)  UNINSTALL=1 ;;
        --yes|-y)     ASSUME_YES=1 ;;
        -h|--help)    usage; exit 0 ;;
        *)            usage; die "Unknown option: $1" ;;
    esac
    shift
done

if [ -n "$COLOR" ] && ! "$KBD_COLOR_SRC" --parse "$COLOR" >/dev/null; then
    "$KBD_COLOR_SRC" list; die "Unknown colour: $COLOR"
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
fi

setup_color_tools
[ -z "$COLOR" ] || "$KBD_COLOR" "$COLOR"
[ -z "$SHORTCUT" ] || add_shortcut "$SHORTCUT"
if [ -n "$BRIGHTNESS" ]; then
    for led in $(kbd_leds); do sysfs_write "$led/brightness" "$BRIGHTNESS"; done
    ok "Brightness set to $BRIGHTNESS"
fi
exit 0
