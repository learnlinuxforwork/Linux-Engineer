# Rocky Linux 10 installers. Sourced by install.sh.

# add_dnf_repo <file-name> <repo file contents>
add_dnf_repo() {
    printf '%s\n' "$2" | sudo tee "/etc/yum.repos.d/$1.repo" >/dev/null
}

# add_dnf_repo_url <file-name> <url of a .repo file>
add_dnf_repo_url() {
    local tmp
    tmp=$(mktemp)
    fetch "$2" "$tmp"
    sudo install -m 0644 "$tmp" "/etc/yum.repos.d/$1.repo"
    rm -f "$tmp"
}

rocky_base() {
    sudo dnf upgrade -y
    sudo dnf install -y epel-release dnf-plugins-core
    sudo crb enable
    pkg_install curl wget gnupg2 git make gcc gcc-c++ jq tmux vim-enhanced neovim ripgrep fd-find \
        bat tree unzip zip rsync python3-pip pipx ShellCheck bash-completion openssl htop btop flatpak
}

rocky_network() {
    pkg_install nmap wireshark tcpdump mtr traceroute iperf3 bind-utils net-tools whois nmap-ncat \
        ethtool wireguard-tools openvpn NetworkManager-openvpn-gnome openssh-clients fuse-sshfs mosh
    sudo usermod -aG wireshark "$USER"
    flatpak_install org.remmina.Remmina
}

# gufw/ufw conflict with firewalld, which Rocky uses and enables by default.
rocky_firewall() {
    pkg_install firewalld firewall-config
    if [ "${ENABLE_FIREWALL:-1}" = 1 ]; then
        sudo systemctl enable --now firewalld
    fi
}

rocky_vscode() {
    add_dnf_repo vscode "[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc"
    pkg_install code
}

# Google's RPM signing key is rejected by EL10's stricter OpenPGP policy
# ("No binding signature"), so use Google's official archive instead of
# turning off signature checks. Update later with: gcloud components update
rocky_gcloud() {
    local tmp
    tmp=$(mktemp -d)
    fetch https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-x86_64.tar.gz \
        "$tmp/gcloud.tar.gz"
    sudo rm -rf /opt/google-cloud-sdk
    sudo tar -xzf "$tmp/gcloud.tar.gz" -C /opt
    rm -rf "$tmp"
    sudo /opt/google-cloud-sdk/install.sh --quiet --usage-reporting=false \
        --path-update=false --command-completion=false
    sudo ln -sf /opt/google-cloud-sdk/bin/{gcloud,gsutil,bq} /usr/local/bin/
    /usr/local/bin/gcloud --version | head -1
}

rocky_terraform() {
    add_dnf_repo_url hashicorp https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
    pkg_install terraform
}

# Podman is Rocky's native container engine; podman-docker provides the
# `docker` command. Docker CE would require removing Podman.
rocky_docker() {
    pkg_install podman podman-docker podman-compose buildah skopeo
    sudo touch /etc/containers/nodocker
}

rocky_kubectl() {
    local minor
    minor=$(curl -fsSL https://dl.k8s.io/release/stable.txt | cut -d. -f1,2)
    add_dnf_repo kubernetes "[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/$minor/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/$minor/rpm/repodata/repomd.xml.key"
    pkg_install kubectl
}

rocky_gh() {
    add_dnf_repo_url gh-cli https://cli.github.com/packages/rpm/gh-cli.repo
    pkg_install gh
}

rocky_ansible() { pkg_install ansible-core; }
rocky_vlc()     { flatpak_install org.videolan.VLC; }

# Surfshark has no RPM; its official Snap is used instead.
rocky_surfshark() {
    pkg_install snapd
    sudo systemctl enable --now snapd.socket
    [ -e /snap ] || sudo ln -s /var/lib/snapd/snap /snap
    sudo snap wait system seed.loaded
    sudo snap install surfshark
}

rocky_obs() {
    local app=com.obsproject.Studio runtime ver
    flatpak_install "$app"
    runtime=$(flatpak info --show-runtime "$app")
    ver=$(flatpak info --show-metadata "$runtime" 2>/dev/null |
          awk '/^\[Extension org.freedesktop.Platform.VAAPI.Intel\]/{f=1;next} /^\[/{f=0} f&&/^version=/{sub("version=","");print;exit}')
    if [ "${CPU_ENCODER:-0}" = 0 ] && [ -n "$ver" ]; then
        flatpak_install "org.freedesktop.Platform.VAAPI.Intel//$ver" || warn "Intel VA-API extension not installed"
    fi
    local args=("$HOME/.var/app/$app/config/obs-studio" --flatpak)
    [ "${CPU_ENCODER:-0}" = 1 ] && args+=(--cpu-encoder)
    "$REPO_DIR/obs/restore-config.sh" "${args[@]}"
}
