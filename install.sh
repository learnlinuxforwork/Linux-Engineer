#!/usr/bin/env bash
# Linux Engineer desktop setup for Ubuntu 26.04 LTS, RHEL 10.2, Rocky Linux 10
# and NixOS 26.05.
# Run from a terminal on a fresh install, as your normal user:
#
#   ./install.sh                 check the hardware, then install everything
#   ./install.sh --check-only    only run the hardware/OS check
#   ./install.sh --list          list the components
#   ./install.sh --skip surfshark,obs
#   ./install.sh --only vscode,kubectl
set -uo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
# Installers put tools here (AWS CLI, Helm, gcloud, Claude Code); some check PATH.
export PATH="/usr/local/bin:$HOME/.local/bin:$PATH"
. "$REPO_DIR/lib/common.sh"
. "$REPO_DIR/lib/preflight.sh"
. "$REPO_DIR/lib/apps.sh"

COMPONENTS=(base flatpak network firewall vscode awscli gcloud terraform ansible docker
            virtualbox kubectl helm gh claude-code kooha mattermost onlyoffice vlc surfshark obs
            kbd-backlight)

usage() {
    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
    cat <<'EOF'
Options:
  --check-only     Run the hardware/OS check and exit
  --list           List the components and exit
  --only a,b       Install only these components
  --skip a,b       Install everything except these components
  --cpu-encoder    Set OBS to record with x264 instead of Intel QuickSync
  --no-firewall    Install the firewall tools but don't turn the firewall on
  --yes            Don't ask for confirmation
  -h, --help       Show this help
EOF
}

CHECK_ONLY=0; ONLY=""; SKIP=""; CPU_ENCODER=0; ENABLE_FIREWALL=1; ASSUME_YES=0
while [ $# -gt 0 ]; do
    case "$1" in
        --check-only)  CHECK_ONLY=1 ;;
        --list)        printf '%s\n' "${COMPONENTS[@]}"; exit 0 ;;
        --only)        ONLY="${2:?--only needs a list}"; shift ;;
        --skip)        SKIP="${2:?--skip needs a list}"; shift ;;
        --cpu-encoder) CPU_ENCODER=1 ;;
        --no-firewall) ENABLE_FIREWALL=0 ;;
        --yes|-y)      ASSUME_YES=1 ;;
        -h|--help)     usage; exit 0 ;;
        *)             usage; die "Unknown option: $1" ;;
    esac
    shift
done
for c in ${ONLY//,/ } ${SKIP//,/ }; do
    [[ " ${COMPONENTS[*]} " == *" ${c,,} "* ]] || die "Unknown component: $c (see --list)"
done
export CPU_ENCODER ENABLE_FIREWALL REPO_DIR

detect_os
if ! run_preflight; then
    exit 1
fi
[ "$CHECK_ONLY" = 1 ] && exit 0

if [ "$PREFLIGHT_WARNS" -gt 0 ] && ! confirm "Continue despite the warnings?"; then
    exit 1
fi

case "$OS_FAMILY" in
    debian) . "$REPO_DIR/lib/ubuntu.sh"; P=ubuntu ;;
    rhel)   . "$REPO_DIR/lib/rhel.sh";   P=rhel ;;
    nixos)  . "$REPO_DIR/lib/nixos.sh";  P=nixos ;;
esac

LOG="$HOME/linux-engineer-install-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG") 2>&1
info "Logging to $LOG"
confirm "Install the Linux Engineer desktop on $OS_NAME?" || exit 1
sudo_keepalive
trap '[ -n "${SUDO_KEEPALIVE_PID:-}" ] && kill "$SUDO_KEEPALIVE_PID" 2>/dev/null' EXIT

if [ "$OS_FAMILY" = nixos ]; then
    # One declarative rebuild installs every selected component.
    step nixos-rebuild nixos_rebuild
    step obs           nixos_obs
else
    step base        "${P}_base"
    step flatpak     setup_flathub
    step network     "${P}_network"
    step firewall    "${P}_firewall"
    step vscode      "${P}_vscode"
    step awscli      install_awscli
    step gcloud      "${P}_gcloud"
    step terraform   "${P}_terraform"
    step ansible     "${P}_ansible"
    step docker      "${P}_docker"
    step virtualbox  "${P}_virtualbox"
    step kubectl     "${P}_kubectl"
    step helm        install_helm
    step gh          "${P}_gh"
    step claude-code install_claude_code
    step kooha       install_kooha
    step mattermost  install_mattermost
    step onlyoffice  install_onlyoffice
    step vlc         "${P}_vlc"
    step surfshark   "${P}_surfshark"
    step obs         "${P}_obs"
fi
# Clevo laptops: installs the keyboard backlight driver only if it's missing.
step kbd-backlight "$REPO_DIR/hardware/clevo-keyboard-backlight.sh" --yes

heading "Summary"
[ ${#INSTALLED[@]} -gt 0 ] && ok   "Installed: ${INSTALLED[*]}"
[ ${#SKIPPED[@]}   -gt 0 ] && info "Skipped:   ${SKIPPED[*]}"
[ ${#FAILED[@]}    -gt 0 ] && fail "Failed:    ${FAILED[*]} - rerun with --only $(IFS=,; echo "${FAILED[*]}")"

cat <<EOF

Next steps:
  1. Log out and back in (or reboot) so group changes (docker, wireshark, vboxusers) take effect.$(
     [ "$OS_FAMILY" = nixos ] && printf '\n     NixOS: settings are in /etc/nixos/linux-engineer-settings.nix; Surfshark is\n     set up by importing its WireGuard/OpenVPN configs into NetworkManager.')
  2. Sign in to your tools:
       aws configure          gcloud init          gh auth login
       claude                 surfshark (open the app and log in)
  3. Open OBS: connect YouTube under Settings -> Stream, and pick your screen
     in the Screen Capture source.$(
     [ -x "$HOME/.local/bin/kbd-color" ] && printf '\n  4. Keyboard colour: run kbd-color (menu), kbd-color purple or kbd-color next.')
Full log: $LOG
EOF
[ ${#FAILED[@]} -eq 0 ]
