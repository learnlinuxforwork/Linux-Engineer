# Shared helpers. Sourced by install.sh.

if [ -t 1 ]; then
    C_RED=$'\e[31m'; C_GRN=$'\e[32m'; C_YLW=$'\e[33m'; C_BLU=$'\e[34m'; C_BLD=$'\e[1m'; C_OFF=$'\e[0m'
else
    C_RED=; C_GRN=; C_YLW=; C_BLU=; C_BLD=; C_OFF=
fi

info()    { printf '%s==>%s %s\n' "$C_BLU" "$C_OFF" "$*"; }
ok()      { printf '  %s[ OK ]%s %s\n' "$C_GRN" "$C_OFF" "$*"; }
warn()    { printf '  %s[WARN]%s %s\n' "$C_YLW" "$C_OFF" "$*"; }
fail()    { printf '  %s[FAIL]%s %s\n' "$C_RED" "$C_OFF" "$*"; }
heading() { printf '\n%s%s%s\n' "$C_BLD" "$*" "$C_OFF"; }
die()     { printf '%sError:%s %s\n' "$C_RED" "$C_OFF" "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

# Ask a yes/no question; --yes answers yes automatically.
confirm() {
    [ "${ASSUME_YES:-0}" = 1 ] && return 0
    local reply
    read -r -p "$1 [y/N] " reply
    [[ "$reply" =~ ^[Yy] ]]
}

# Keep the sudo timestamp fresh for the whole run.
sudo_keepalive() {
    sudo -v || die "sudo access is required."
    ( while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done ) 2>/dev/null &
    SUDO_KEEPALIVE_PID=$!
}

# Run one component in a subshell so a failure is recorded instead of
# stopping the whole install.
INSTALLED=()
FAILED=()
SKIPPED=()
step() {
    local name="$1"; shift
    if ! component_enabled "$name"; then
        SKIPPED+=("$name")
        return 0
    fi
    heading "[$name]"
    # Not inside `if`: bash ignores set -e in a subshell whose status is tested.
    local rc
    ( set -euo pipefail; "$@" )
    rc=$?
    if [ "$rc" -eq 0 ]; then
        INSTALLED+=("$name")
        ok "$name"
    else
        FAILED+=("$name")
        fail "$name (see log)"
    fi
}

# Names that aren't components (e.g. nixos-rebuild) always run.
component_enabled() {
    local name="${1,,}" c
    [[ " ${COMPONENTS[*]} " == *" $name "* ]] || return 0
    if [ -n "${ONLY:-}" ]; then
        for c in ${ONLY//,/ }; do [ "${c,,}" = "$name" ] && return 0; done
        return 1
    fi
    for c in ${SKIP//,/ }; do [ "${c,,}" = "$name" ] && return 1; done
    return 0
}

# Install packages; if the batch fails, retry one by one so a single
# missing package doesn't block the rest. Fails if any package is missing.
pkg_install() {
    local missing=() p
    if [ "$OS_FAMILY" = debian ]; then
        sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$@" && return 0
        for p in "$@"; do
            sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$p" || missing+=("$p")
        done
    else
        sudo dnf install -y "$@" && return 0
        for p in "$@"; do
            sudo dnf install -y "$p" || missing+=("$p")
        done
    fi
    if [ ${#missing[@]} -gt 0 ]; then
        warn "Could not install: ${missing[*]}"
        return 1
    fi
}

flatpak_install() {
    sudo flatpak install -y --noninteractive flathub "$@"
}

# Download to a temp file over HTTPS, failing on HTTP errors.
fetch() {
    curl -fsSL --retry 3 --proto '=https' --tlsv1.2 -o "$2" "$1"
}
