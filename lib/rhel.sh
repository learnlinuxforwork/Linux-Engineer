# RHEL 10.2 and Rocky Linux 10 installers. Sourced by install.sh.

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

# EPEL needs the CodeReady Builder (RHEL) / CRB (Rocky) repo for some packages.
rhel_base() {
    sudo dnf upgrade -y
    sudo dnf install -y dnf-plugins-core
    if [ "$OS_ID" = rhel ]; then
        sudo subscription-manager repos --enable "codeready-builder-for-rhel-10-$(uname -m)-rpms"
        sudo dnf install -y https://dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm
    else
        sudo dnf install -y epel-release
        sudo crb enable
    fi
    pkg_install curl wget gnupg2 git make gcc gcc-c++ jq tmux vim-enhanced neovim ripgrep fd-find \
        bat tree unzip zip rsync python3-pip pipx ShellCheck bash-completion openssl htop btop flatpak
}

rhel_network() {
    pkg_install nmap wireshark tcpdump mtr traceroute iperf3 bind-utils net-tools whois nmap-ncat \
        ethtool wireguard-tools openvpn NetworkManager-openvpn-gnome openssh-clients fuse-sshfs mosh
    sudo usermod -aG wireshark "$USER"
    flatpak_install org.remmina.Remmina
}

# gufw/ufw conflict with firewalld, which RHEL and Rocky use and enable by default.
rhel_firewall() {
    pkg_install firewalld firewall-config
    if [ "${ENABLE_FIREWALL:-1}" = 1 ]; then
        sudo systemctl enable --now firewalld
    fi
}

rhel_vscode() {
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
rhel_gcloud() {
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

rhel_terraform() {
    add_dnf_repo_url hashicorp https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
    pkg_install terraform
}

# Podman is the native container engine on RHEL and Rocky; podman-docker provides the
# `docker` command. Docker CE would require removing Podman.
rhel_docker() {
    pkg_install podman podman-docker podman-compose buildah skopeo
    sudo touch /etc/containers/nodocker
}

# Oracle's EL10 repo; installs the newest release line (rerun to move to a new one).
rhel_virtualbox() {
    local series
    series=$(vbox_series)
    add_dnf_repo virtualbox "[virtualbox]
name=Oracle VirtualBox for EL10
baseurl=https://download.virtualbox.org/virtualbox/rpm/el/10/\$basearch
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://www.virtualbox.org/download/oracle_vbox_2016.asc"
    pkg_install gcc make perl elfutils-libelf-devel
    sudo dnf install -y "kernel-devel-$(uname -r)" || sudo dnf install -y kernel-devel
    pkg_install "VirtualBox-$series"
    sudo /sbin/vboxconfig || warn "VirtualBox kernel modules not built yet - reboot, then run: sudo /sbin/vboxconfig"
    sudo usermod -aG vboxusers "$USER"
}

rhel_kubectl() {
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

rhel_gh() {
    add_dnf_repo_url gh-cli https://cli.github.com/packages/rpm/gh-cli.repo
    pkg_install gh
}

rhel_ansible() { pkg_install ansible-core; }
rhel_vlc()     { flatpak_install org.videolan.VLC; }

# Surfshark has no RPM; its official Snap is used instead.
rhel_surfshark() {
    pkg_install snapd
    sudo systemctl enable --now snapd.socket
    [ -e /snap ] || sudo ln -s /var/lib/snapd/snap /snap
    sudo snap wait system seed.loaded
    sudo snap install surfshark
}

rhel_obs() {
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
