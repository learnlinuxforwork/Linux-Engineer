# Ubuntu 26.04 LTS installers. Sourced by install.sh.

# add_apt_repo <name> <key-url> <deb line using KEYRING as the signed-by path>
add_apt_repo() {
    local name="$1" key_url="$2" line="$3" tmp keyring="/etc/apt/keyrings/$1.gpg"
    tmp=$(mktemp)
    fetch "$key_url" "$tmp"
    sudo install -d -m 0755 /etc/apt/keyrings
    if grep -q -- '-----BEGIN PGP' "$tmp"; then
        gpg --dearmor < "$tmp" | sudo tee "$keyring" >/dev/null
    else
        sudo install -m 0644 "$tmp" "$keyring"
    fi
    sudo chmod 0644 "$keyring"
    rm -f "$tmp"
    echo "${line//KEYRING/$keyring}" | sudo tee "/etc/apt/sources.list.d/$name.list" >/dev/null
}

ubuntu_base() {
    sudo apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get full-upgrade -y
    pkg_install ca-certificates curl wget gnupg software-properties-common apt-transport-https \
        build-essential git make jq tmux vim neovim ripgrep fd-find bat tree unzip zip rsync \
        python3-pip pipx shellcheck bash-completion openssl htop btop flatpak
    sudo add-apt-repository -y universe
    sudo add-apt-repository -y multiverse
}

ubuntu_network() {
    echo "wireshark-common wireshark-common/install-setuid boolean true" | sudo debconf-set-selections
    pkg_install nmap wireshark tcpdump mtr-tiny traceroute iperf3 dnsutils net-tools whois \
        netcat-openbsd ethtool wireguard-tools openvpn network-manager-openvpn-gnome \
        openssh-client sshfs mosh remmina remmina-plugin-rdp remmina-plugin-vnc
    sudo usermod -aG wireshark "$USER"
}

ubuntu_firewall() {
    pkg_install ufw gufw
    if [ "${ENABLE_FIREWALL:-1}" = 1 ]; then
        sudo ufw default deny incoming
        sudo ufw default allow outgoing
        sudo ufw --force enable
    fi
}

ubuntu_vscode() {
    add_apt_repo vscode https://packages.microsoft.com/keys/microsoft.asc \
        "deb [arch=amd64 signed-by=KEYRING] https://packages.microsoft.com/repos/code stable main"
    sudo apt-get update
    pkg_install code
}

ubuntu_gcloud() {
    add_apt_repo google-cloud-sdk https://packages.cloud.google.com/apt/doc/apt-key.gpg \
        "deb [signed-by=KEYRING] https://packages.cloud.google.com/apt cloud-sdk main"
    sudo apt-get update
    pkg_install google-cloud-cli
}

ubuntu_terraform() {
    add_apt_repo hashicorp https://apt.releases.hashicorp.com/gpg \
        "deb [arch=amd64 signed-by=KEYRING] https://apt.releases.hashicorp.com $UBUNTU_CODENAME main"
    sudo apt-get update
    pkg_install terraform
}

ubuntu_docker() {
    add_apt_repo docker https://download.docker.com/linux/ubuntu/gpg \
        "deb [arch=amd64 signed-by=KEYRING] https://download.docker.com/linux/ubuntu $UBUNTU_CODENAME stable"
    sudo apt-get update
    pkg_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker "$USER"
}

# Oracle's repo; installs the newest release line (rerun to move to a new one).
# Kernel modules are built by the package for the running kernel.
ubuntu_virtualbox() {
    local series
    series=$(vbox_series)
    add_apt_repo virtualbox https://www.virtualbox.org/download/oracle_vbox_2016.asc \
        "deb [arch=amd64 signed-by=KEYRING] https://download.virtualbox.org/virtualbox/debian $UBUNTU_CODENAME contrib"
    sudo apt-get update
    pkg_install build-essential "linux-headers-$(uname -r)" || pkg_install build-essential linux-headers-generic
    pkg_install "virtualbox-$series"
    sudo usermod -aG vboxusers "$USER"
    VBoxManage --version
}

ubuntu_kubectl() {
    local minor
    minor=$(curl -fsSL https://dl.k8s.io/release/stable.txt | cut -d. -f1,2)
    add_apt_repo kubernetes "https://pkgs.k8s.io/core:/stable:/$minor/deb/Release.key" \
        "deb [signed-by=KEYRING] https://pkgs.k8s.io/core:/stable:/$minor/deb/ /"
    sudo apt-get update
    pkg_install kubectl
}

ubuntu_gh() {
    add_apt_repo github-cli https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        "deb [arch=amd64 signed-by=KEYRING] https://cli.github.com/packages stable main"
    sudo apt-get update
    pkg_install gh
}

ubuntu_ansible() { pkg_install ansible; }
ubuntu_vlc()     { pkg_install vlc; }

ubuntu_surfshark() {
    local tmp
    tmp=$(mktemp)
    fetch https://downloads.surfshark.com/linux/debian-install.sh "$tmp"
    sh "$tmp"
    rm -f "$tmp"
}

ubuntu_obs() {
    sudo add-apt-repository -y ppa:obsproject/obs-studio
    sudo apt-get update
    pkg_install obs-studio ffmpeg v4l-utils
    if [ "${CPU_ENCODER:-0}" = 0 ]; then
        pkg_install intel-media-va-driver-non-free libmfx-gen1.2 vainfo
    fi
    local args=("$HOME/.config/obs-studio")
    [ "${CPU_ENCODER:-0}" = 1 ] && args+=(--cpu-encoder)
    "$REPO_DIR/obs/restore-config.sh" "${args[@]}"
}
