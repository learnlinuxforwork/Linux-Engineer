# Installers that work the same on Ubuntu and Rocky. Sourced by install.sh.

setup_flathub() {
    have flatpak || pkg_install flatpak
    sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
}

install_kooha()      { flatpak_install io.github.seadve.Kooha; }
install_mattermost() { flatpak_install com.mattermost.Desktop; }
install_onlyoffice() { flatpak_install org.onlyoffice.desktopeditors; }

install_awscli() {
    local tmp
    tmp=$(mktemp -d)
    fetch https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip "$tmp/awscliv2.zip"
    unzip -q "$tmp/awscliv2.zip" -d "$tmp"
    sudo "$tmp/aws/install" --update
    rm -rf "$tmp"
    /usr/local/bin/aws --version
}

install_helm() {
    local tmp
    tmp=$(mktemp)
    fetch https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 "$tmp"
    bash "$tmp"
    rm -f "$tmp"
}

# Claude Code's native installer puts `claude` in ~/.local/bin for this user.
install_claude_code() {
    local tmp
    tmp=$(mktemp)
    fetch https://claude.ai/install.sh "$tmp"
    bash "$tmp"
    rm -f "$tmp"
}

# Newest VirtualBox release line from Oracle, e.g. "7.2" (package virtualbox-7.2).
vbox_series() {
    local latest
    latest=$(curl -fsSL https://download.virtualbox.org/virtualbox/LATEST.TXT)
    [[ "$latest" =~ ^[0-9]+\.[0-9]+ ]] || { warn "Couldn't read the latest VirtualBox version"; return 1; }
    echo "${BASH_REMATCH[0]}"
}
