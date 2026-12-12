# Hardware and OS compatibility check. Sourced by install.sh.
#
# Reference machine (fully tested): Clevo NS5x/NS7xPU laptop, Intel Core i5-1240P
# (16 threads), Intel Iris Xe, 64 GB RAM, 1920x1080, NexiGo N960E webcam + mic.

MIN_RAM_GB=8;     REC_RAM_GB=16
MIN_THREADS=4;    REC_THREADS=8
MIN_DISK_GB=30;   REC_DISK_GB=60

PREFLIGHT_FAILS=0
PREFLIGHT_WARNS=0
pf_ok()   { ok "$*"; }
pf_warn() { warn "$*"; PREFLIGHT_WARNS=$((PREFLIGHT_WARNS + 1)); }
pf_fail() { fail "$*"; PREFLIGHT_FAILS=$((PREFLIGHT_FAILS + 1)); }

detect_os() {
    [ -r /etc/os-release ] || die "Cannot read /etc/os-release."
    . /etc/os-release
    OS_ID="${ID:-unknown}"
    OS_VERSION="${VERSION_ID:-unknown}"
    OS_NAME="${PRETTY_NAME:-$OS_ID $OS_VERSION}"
    case "$OS_ID" in
        ubuntu)     OS_FAMILY=debian ;;
        rhel|rocky) OS_FAMILY=rhel ;;
        nixos)      OS_FAMILY=nixos ;;
        *)          OS_FAMILY=unsupported ;;
    esac
}

# version_ge A B: true if version A >= B (e.g. 10.2 >= 10.2, 26.11 >= 26.05)
version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

check_os() {
    local supported="needs Ubuntu 26.04 LTS, RHEL 10.2, Rocky Linux 10 or NixOS 26.05+"
    case "$OS_ID" in
        ubuntu)
            if [ "$OS_VERSION" = "26.04" ]; then pf_ok "OS: $OS_NAME"
            else pf_fail "OS: $OS_NAME is not supported ($supported)"; fi ;;
        rhel)
            if [ "${OS_VERSION%%.*}" != 10 ]; then pf_fail "OS: $OS_NAME is not supported ($supported)"
            elif version_ge "$OS_VERSION" 10.2; then pf_ok "OS: $OS_NAME"
            else pf_warn "OS: $OS_NAME - tested on RHEL 10.2; run 'sudo dnf upgrade' first"; fi
            if [ -s /etc/pki/consumer/cert.pem ]; then
                pf_ok "Red Hat subscription: system is registered"
            else
                pf_fail "Red Hat subscription: not registered - run 'sudo rhc connect' or 'sudo subscription-manager register'"
            fi ;;
        rocky)
            if [ "${OS_VERSION%%.*}" = 10 ]; then pf_ok "OS: $OS_NAME"
            else pf_fail "OS: $OS_NAME is not supported ($supported)"; fi ;;
        nixos)
            if version_ge "${OS_VERSION}" 26.05; then pf_ok "OS: $OS_NAME"
            else pf_fail "OS: $OS_NAME is not supported ($supported)"; fi ;;
        *)
            pf_fail "OS: $OS_NAME is not supported ($supported)" ;;
    esac
    if [ "$(uname -m)" = x86_64 ]; then
        pf_ok "Architecture: x86_64"
    else
        pf_fail "Architecture: $(uname -m) (needs x86_64)"
    fi
}

check_user() {
    if [ "$(id -u)" = 0 ]; then
        pf_fail "Running as root - run as your normal user (the script uses sudo when needed)"
    elif have sudo; then
        pf_ok "User: $USER (sudo available)"
    else
        pf_fail "sudo is not installed"
    fi
}

check_cpu_ram_disk() {
    local threads model ram_gb disk_gb
    threads=$(nproc)
    model=$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo)
    if [ "$threads" -lt "$MIN_THREADS" ]; then
        pf_fail "CPU: $model, $threads threads (minimum $MIN_THREADS)"
    elif [ "$threads" -lt "$REC_THREADS" ]; then
        pf_warn "CPU: $model, $threads threads (recommended $REC_THREADS+, reference 16)"
    else
        pf_ok "CPU: $model, $threads threads"
    fi
    if grep -qE 'vmx|svm' /proc/cpuinfo; then
        pf_ok "CPU virtualization (VT-x/AMD-V): available"
    else
        pf_warn "CPU virtualization: not available or disabled in BIOS (needed for local VMs)"
    fi

    ram_gb=$(awk '/MemTotal/{printf "%d", ($2/1048576)+0.5}' /proc/meminfo)
    if [ "$ram_gb" -lt "$MIN_RAM_GB" ]; then
        pf_fail "RAM: ${ram_gb} GB (minimum $MIN_RAM_GB GB)"
    elif [ "$ram_gb" -lt "$REC_RAM_GB" ]; then
        pf_warn "RAM: ${ram_gb} GB (recommended $REC_RAM_GB GB+, reference 64 GB)"
    else
        pf_ok "RAM: ${ram_gb} GB"
    fi

    disk_gb=$(df -BG --output=avail / | tail -1 | tr -dc '0-9')
    if [ "$disk_gb" -lt "$MIN_DISK_GB" ]; then
        pf_fail "Free disk on /: ${disk_gb} GB (minimum $MIN_DISK_GB GB)"
    elif [ "$disk_gb" -lt "$REC_DISK_GB" ]; then
        pf_warn "Free disk on /: ${disk_gb} GB (recommended $REC_DISK_GB GB+ for containers and recordings)"
    else
        pf_ok "Free disk on /: ${disk_gb} GB"
    fi
}

# Sets CPU_ENCODER=1 when there is no Intel GPU for QuickSync.
check_gpu() {
    local card vendor found=0
    for card in /sys/class/drm/card[0-9]; do
        [ -r "$card/device/vendor" ] || continue
        vendor=$(cat "$card/device/vendor")
        case "$vendor" in
            0x8086) found=1 ;;
        esac
    done
    if [ "$found" = 1 ]; then
        pf_ok "GPU: Intel (QuickSync hardware encoding for OBS)"
    else
        pf_warn "GPU: no Intel GPU found - OBS will record with the x264 CPU encoder"
        CPU_ENCODER=1
    fi
}

check_display() {
    local mode best=""
    for mode in /sys/class/drm/card*-*/modes; do
        [ -s "$mode" ] && [ "$(cat "${mode%/modes}/status" 2>/dev/null)" = connected ] || continue
        best=$(head -1 "$mode")
        break
    done
    if [ -z "$best" ]; then
        pf_warn "Display: could not read resolution"
    else
        local w=${best%x*}
        if [ "$w" -ge 1920 ]; then
            pf_ok "Display: $best (${XDG_SESSION_TYPE:-unknown session})"
        else
            pf_warn "Display: $best - OBS is set up for 1920x1080 and will need adjusting"
        fi
    fi
}

check_webcam_mic() {
    local dev name cams=() nexigo=0
    for dev in /sys/class/video4linux/video*; do
        [ -e "$dev" ] || continue
        [ "$(cat "$dev/index" 2>/dev/null)" = 0 ] || continue
        name=$(cat "$dev/name")
        case "$name" in *"IR Camera"*|*"IR Camer"*) continue ;; esac
        cams+=("$name")
        case "$name" in *NexiGo*N960E*) nexigo=1 ;; esac
    done
    if [ ${#cams[@]} -eq 0 ]; then
        pf_warn "Webcam: none connected - plug it in now for the OBS webcam source to work"
    elif [ "$nexigo" = 1 ]; then
        pf_ok "Webcam: NexiGo N960E connected (matches the OBS config)"
    else
        pf_warn "Webcam: ${cams[0]} - not the NexiGo N960E; reselect it in OBS after install"
    fi

    if ls /dev/snd/pcmC*D*c >/dev/null 2>&1; then
        if grep -qi nexigo /proc/asound/cards 2>/dev/null; then
            pf_ok "Microphone: NexiGo N960E mic found"
        else
            pf_warn "Microphone: found, but not the NexiGo - reselect it in OBS after install"
        fi
    else
        pf_warn "Microphone: no recording device found"
    fi
}

check_network() {
    local reachable=1
    if have curl; then
        curl -fsS --max-time 10 -o /dev/null https://github.com || reachable=0
    else
        timeout 10 bash -c 'exec 3<>/dev/tcp/github.com/443' 2>/dev/null || reachable=0
    fi
    if [ "$reachable" = 1 ]; then
        pf_ok "Internet: connected"
    else
        pf_fail "Internet: cannot reach github.com"
    fi
}

# Clevo laptops need an extra driver for the keyboard backlight; the
# kbd-backlight step installs it. Informational only, never a warning.
check_keyboard_backlight() {
    [ -e /sys/bus/wmi/devices/ABBC0F6D-8EA1-11D1-00A0-C90629100000 ] || return 0
    if ls /sys/class/leds/*kbd_backlight* >/dev/null 2>&1; then
        pf_ok "Keyboard backlight: Clevo driver loaded"
    else
        pf_ok "Keyboard backlight: Clevo laptop without the driver - the kbd-backlight step installs it"
    fi
}

run_preflight() {
    heading "Hardware and OS check"
    check_os
    check_user
    check_cpu_ram_disk
    check_gpu
    check_display
    check_webcam_mic
    check_network
    check_keyboard_backlight
    echo
    if [ "$PREFLIGHT_FAILS" -gt 0 ]; then
        fail "$PREFLIGHT_FAILS check(s) failed - fix them before installing."
        return 1
    elif [ "$PREFLIGHT_WARNS" -gt 0 ]; then
        warn "$PREFLIGHT_WARNS warning(s) - the install will work, but see above."
    else
        ok "All checks passed."
    fi
}
