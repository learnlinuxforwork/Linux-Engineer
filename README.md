<div align="center">

# 🐧 Linux-Engineer

**One script that turns a fresh Ubuntu, RHEL, Rocky Linux or NixOS install into a ready-to-work desktop for a DevOps or Linux systems engineer.**

Cloud · Containers · Networking · Remote access · Screen recording

![Ubuntu 26.04 LTS](https://img.shields.io/badge/Ubuntu-26.04_LTS-E95420?logo=ubuntu&logoColor=white)
![RHEL 10.2](https://img.shields.io/badge/RHEL-10.2-EE0000?logo=redhat&logoColor=white)
![Rocky Linux 10](https://img.shields.io/badge/Rocky_Linux-10-10B981?logo=rockylinux&logoColor=white)
![NixOS 26.05](https://img.shields.io/badge/NixOS-26.05-5277C3?logo=nixos&logoColor=white)
![x86_64](https://img.shields.io/badge/arch-x86__64-555)
![Bash](https://img.shields.io/badge/made_with-Bash-4EAA25?logo=gnubash&logoColor=white)

</div>

---

## 🔒 Access, license and terms

> [!IMPORTANT]
> **This repository is private.** To request access, contact **Shea's Tech** at [school@sheastech.io](mailto:school@sheastech.io).
>
> - **License:** GNU AGPL v3.0 or later. See [learnlinuxforwork.com/license](https://learnlinuxforwork.com/license).
> - **Terms and conditions:** by using this project you agree to the [Learn Linux for Work terms](https://learnlinuxforwork.com/terms).
> - **Support:** [Support Learn Linux for Work](https://pay.sheastech.io/b/aEU039dindBv6UU14l). An open source project of Shea's Tech, LLC.
> - **Links:** [Learn Linux for Work Linktree](https://linktr.ee/learnlinuxforwork) · [Shea's Tech Linktree](https://linktr.ee/sheastech)

---

## 📑 Contents

- [Supported systems](#-supported-systems)
- [Quick start](#-quick-start)
- [How NixOS is different](#%EF%B8%8F-how-nixos-is-different)
- [What you get](#-what-you-get)
- [Hardware check](#-hardware-check)
- [After installing](#-after-installing)
- [Task path: beginner to expert](#-task-path-beginner-to-expert)
- [Options](#%EF%B8%8F-options)
- [OBS recording setup](#-obs-recording-setup)
- [Reference hardware](#-reference-hardware)
- [Contributors](#-contributors)

---

## 💻 Supported systems

| | Operating system | Edition | How it's installed |
|:-:|---|---|---|
| ✅ | **Ubuntu 26.04 LTS** | Desktop | apt, vendor repos and Flathub |
| ✅ | **Red Hat Enterprise Linux 10.2** | Workstation, or Server with GUI (registered) | dnf, EPEL, vendor repos and Flathub |
| ✅ | **Rocky Linux 10.x** | Workstation, or Server with GUI | dnf, EPEL, vendor repos and Flathub |
| ✅ | **NixOS 26.05** (or newer) | Any desktop (GNOME, KDE Plasma, …) | A NixOS module + `nixos-rebuild switch` |

> [!NOTE]
> Other distros, older versions and non-x86_64 machines are stopped by the hardware check before anything is installed.
> RHEL must be **registered** with Red Hat (`sudo rhc connect` or `sudo subscription-manager register`) so it can download packages.

---

## 🚀 Quick start

> [!TIP]
> Plug in your webcam first. Run everything as your **normal user**, not root. 

**Preliminary Tasks on Linux - Install the Github CLI**
```bash
sudo apt install gh && gh auth login     # Ubuntu (Make sure that you verify your account and then you will be able to clone the git repo)
```

**1. Install git**

```bash
sudo apt install -y git      # Ubuntu
```
```bash
sudo dnf install -y git      # RHEL or Rocky Linux
```
```bash
nix-shell -p git             # NixOS (git for this shell only)
```

**2. Download this repo**

```bash
git clone https://github.com/learnlinuxforwork/Linux-Engineer.git ~/Linux-Engineer
cd ~/Linux-Engineer
```

**3. Run the installer**

```bash
./install.sh
```

That's it. The script:

1. 🔍 **checks your hardware and OS**, and stops if a required check fails
2. 🔑 asks for your sudo password **once**
3. 📦 installs everything, logging to `~/linux-engineer-install-<date>.log`
4. 📋 prints a summary of what was installed, skipped or failed

> [!TIP]
> If one tool fails, the rest still install. Retry just that one:
> `./install.sh --only <name>`

---

## ❄️ How NixOS is different

NixOS doesn't install software with commands. You **declare** what you want in `/etc/nixos/configuration.nix`, and `nixos-rebuild` builds the system to match. So on NixOS, `install.sh`:

1. copies [`nixos/linux-engineer.nix`](nixos/linux-engineer.nix) (a NixOS module) to `/etc/nixos/`
2. writes `/etc/nixos/linux-engineer-settings.nix` with your user name and the components you chose
3. backs up `configuration.nix`, then adds `./linux-engineer.nix` to its `imports`
4. runs `sudo nixos-rebuild switch` (if that fails, your old `configuration.nix` is put back)
5. restores the OBS settings into `~/.config/obs-studio`

To change what's installed later, edit `/etc/nixos/linux-engineer-settings.nix` and run `sudo nixos-rebuild switch`, or rerun `./install.sh` with `--only` / `--skip`.

> [!NOTE]
> Using flakes? Make sure your flake imports `configuration.nix` (or `linux-engineer.nix`), and `git add` the new files if `/etc/nixos` is a git repo.

---

## 🧰 What you get

| | Category | Tools |
|:-:|---|---|
| ☁️ | **Cloud** | AWS CLI v2 · Google Cloud CLI (`gcloud`) |
| 🏗️ | **Infrastructure as code** | Terraform · Ansible |
| 🐳 | **Containers & Kubernetes** | Docker (Podman on RHEL/Rocky) · kubectl · Helm |
| 📦 | **Virtual machines** | VirtualBox (always the newest release) |
| 🧑‍💻 | **Development** | Visual Studio Code · Claude Code · Git · GitHub CLI |
| 🌐 | **Networking** | nmap · Wireshark · tcpdump · mtr · traceroute · iperf3 · dig · whois · netcat · ethtool |
| 🔒 | **VPN & security** | Surfshark · WireGuard · OpenVPN · firewall (Gufw / firewall-config / NixOS firewall) |
| 🖥️ | **Remote access** | SSH · sshfs · mosh · Remmina (RDP/VNC) |
| 📊 | **Monitoring** | btop · htop |
| 💬 | **Chat & office** | Mattermost · ONLYOFFICE |
| 🎬 | **Media & recording** | OBS Studio (pre-configured) · Kooha · VLC |
| ⌨️ | **Command line** | build tools · jq · tmux · vim · neovim · ripgrep · fd · bat · tree · rsync · pipx · ShellCheck |

<details>
<summary><b>📦 Where each tool comes from on each system</b></summary>

<br>

| Tool | Ubuntu 26.04 | RHEL 10.2 / Rocky 10 | NixOS 26.05 |
|---|---|---|---|
| Visual Studio Code | Microsoft repo | Microsoft repo | nixpkgs `vscode` |
| Claude Code | Official installer | Official installer | nixpkgs `claude-code` |
| AWS CLI v2 | Official installer | Official installer | nixpkgs `awscli2` |
| Google Cloud CLI | Google repo | Google's official archive in `/opt` | nixpkgs `google-cloud-sdk` |
| Terraform | HashiCorp repo | HashiCorp repo | nixpkgs `terraform` |
| Ansible | Ubuntu | `ansible-core` | nixpkgs `ansible` |
| Containers | Docker CE + Compose (Docker repo) | Podman + `docker` command + podman-compose | Docker (`virtualisation.docker`) + Compose |
| VirtualBox | Oracle repo, newest release line (`virtualbox-7.2` today) | Oracle EL10 repo, newest release line (`VirtualBox-7.2` today) | `virtualisation.virtualbox.host` ([NixOS wiki](https://wiki.nixos.org/wiki/VirtualBox)) |
| kubectl | Kubernetes repo (latest stable) | Kubernetes repo (latest stable) | nixpkgs `kubectl` |
| Helm | Official installer | Official installer | nixpkgs `kubernetes-helm` |
| GitHub CLI | GitHub repo | GitHub repo | nixpkgs `gh` |
| Surfshark | Surfshark's official repo | Surfshark's official Snap | Surfshark's WireGuard/OpenVPN configs in NetworkManager |
| Firewall | ufw + **Gufw**, turned on | firewalld + **firewall-config**, turned on | NixOS firewall (`networking.firewall`), turned on |
| Wireshark · mtr · mosh | Ubuntu | RHEL/Rocky / EPEL | `programs.wireshark` · `programs.mtr` · `programs.mosh` |
| Remmina | Ubuntu | Flathub | nixpkgs `remmina` |
| Mattermost · ONLYOFFICE · Kooha | Flathub | Flathub | nixpkgs |
| VLC | Ubuntu | Flathub | nixpkgs `vlc` |
| OBS Studio | OBS PPA + Intel drivers | Flathub + Intel VA-API extension | `programs.obs-studio` + `intel-media-driver` + `vpl-gpu-rt` |
| Everything else | Ubuntu | RHEL/Rocky / EPEL | nixpkgs |

</details>

<details>
<summary><b>🤔 Why RHEL, Rocky and NixOS get a few different tools</b></summary>

<br>

**RHEL 10.2 and Rocky Linux 10**

- **Extra repos:** EPEL needs Red Hat's *CodeReady Builder* repo (called *CRB* on Rocky). On RHEL the script turns it on with `subscription-manager` and installs EPEL from Fedora; on Rocky it uses `epel-release` and `crb enable`.
- **Firewall:** Gufw needs ufw, which conflicts with firewalld, the firewall RHEL and Rocky ship and enable. They get firewalld's own GUI, **firewall-config**.
- **Docker:** Docker CE's install steps remove the built-in Podman. Podman runs the same images, and `podman-docker` gives you the `docker` command.
- **Google Cloud CLI:** Google's RPM signing key fails EL10's stricter key checks, so the script installs Google's official archive into `/opt/google-cloud-sdk` instead of turning off signature checks. Update it with `sudo gcloud components update`.
- **Surfshark:** there's no Surfshark RPM package. Surfshark publishes its app as a Snap, so the script installs `snapd` from EPEL.

**NixOS 26.05**

- **Everything comes from nixpkgs**, so tools that use their own installers elsewhere (AWS CLI, Helm, Claude Code) use the NixOS packages instead. Those installers' downloads don't run on NixOS anyway.
- **Unfree packages:** only VS Code, Terraform and Claude Code are allowed, through `allowUnfreePredicate`.
- **Surfshark:** there's no NixOS package. Download your WireGuard or OpenVPN configs from Surfshark's website and import them in **Settings → Network → VPN**.
- **Firewall:** NixOS has its own firewall (on by default). There's no GUI; open ports with `networking.firewall.allowedTCPPorts` in your config.
- **OBS:** nixpkgs builds OBS with QuickSync and FDK AAC, so it uses exactly the same settings as Ubuntu.

</details>

---

## 🔍 Hardware check

Before installing anything, the script checks the machine:

- ❌ **stops** the install
- ⚠️ **warns** and asks before continuing

| Check | ❌ Stops if | ⚠️ Warns if |
|---|---|---|
| Operating system | not Ubuntu 26.04, RHEL 10, Rocky 10 or NixOS 26.05+ | RHEL older than 10.2 |
| Red Hat subscription | RHEL not registered | |
| Architecture | not x86_64 | |
| User | root, or no sudo | |
| CPU | under 4 threads | under 8 threads, or virtualization off |
| RAM | under 8 GB | under 16 GB |
| Free disk | under 30 GB | under 60 GB |
| GPU | | not Intel (OBS falls back to CPU encoding) |
| Display | | narrower than 1920 px |
| Webcam & mic | | missing, or not the NexiGo N960E |
| Internet | can't reach github.com | |

Run just the check:

```bash
./install.sh --check-only
```

Example output on the reference machine:

```text
Hardware and OS check
  [ OK ] OS: Ubuntu 26.04.1 LTS
  [ OK ] Architecture: x86_64
  [ OK ] User: warlord (sudo available)
  [ OK ] CPU: 12th Gen Intel(R) Core(TM) i5-1240P, 16 threads
  [ OK ] CPU virtualization (VT-x/AMD-V): available
  [ OK ] RAM: 62 GB
  [ OK ] Free disk on /: 151 GB
  [ OK ] GPU: Intel (QuickSync hardware encoding for OBS)
  [ OK ] Display: 1920x1080 (wayland)
  [ OK ] Webcam: NexiGo N960E connected (matches the OBS config)
  [ OK ] Microphone: NexiGo N960E mic found
  [ OK ] Internet: connected

  [ OK ] All checks passed.
```

---

## ✅ After installing

**1. Log out and back in.** This turns on your new `docker`, `wireshark` and `vboxusers` group access.

**2. Sign in to your tools:**

| Tool | Command |
|---|---|
| AWS | `aws configure` |
| Google Cloud | `gcloud init` |
| GitHub | `gh auth login` |
| Claude Code | `claude` |
| Surfshark | open the app and log in (NixOS: import Surfshark's VPN configs) |

**3. Finish OBS setup:**
- connect YouTube under **Settings → Stream**
- pick your screen in the **Screen Capture** source

---

<details>
<summary><b>📦 VirtualBox: staying on the latest version, and common fixes</b></summary>

<br>

- **Staying current:** on Ubuntu, RHEL and Rocky, the script asks Oracle for the newest release (`LATEST.TXT`) and installs that release line from Oracle's repo. Normal system updates keep it patched. When Oracle starts a new line (for example 7.3), rerun `./install.sh --only virtualbox`. On NixOS, VirtualBox updates with your NixOS channel.
- **Extension Pack:** not installed by default (it's under Oracle's PUEL license). On NixOS, set `virtualboxExtensionPack = true;` in `/etc/nixos/linux-engineer-settings.nix`. The [NixOS wiki](https://wiki.nixos.org/wiki/VirtualBox) warns this causes frequent recompilation.
- **Secure Boot:** VirtualBox's kernel modules must be signed before they'll load. If VMs won't start and Secure Boot is on, sign the modules or turn Secure Boot off.
- **After a kernel update** (Ubuntu, RHEL, Rocky): if VMs stop starting, rebuild the modules with `sudo /sbin/vboxconfig`.
- **`VERR_VMX_IN_VMX_ROOT_MODE`:** newer kernels let KVM claim the CPU's virtualization at boot. Add the kernel parameter `kvm.enable_virt_at_load=0`, or unload KVM (`sudo modprobe -r kvm_intel`) while using VirtualBox.
- **`NS_ERROR_FAILURE` on start:** turn on virtualization (VT-x/AMD-V) in your UEFI/BIOS. The hardware check warns about this.

</details>

---

## 🎯 Task path: beginner to expert

New to some of these tools? **[TASKS.md](TASKS.md)** has 44 hands-on tasks that use them, from your first terminal commands to running production systems. Each task has a checkbox and a clear **✔ Done when** line.

| Level | Example tasks |
|---|---|
| 🟢 **Beginner** | Read your hardware report · watch processes in btop · set file permissions · read system logs · record a how-to video in OBS |
| 🟡 **Intermediate** | Map your LAN with nmap · capture a TCP handshake in Wireshark · set up key-only SSH · build a Docker image · host a static site on AWS or GCP |
| 🟠 **Advanced** | Build a VPC with Terraform · configure servers with Ansible · deploy to Kubernetes with Helm · add CI with GitHub Actions · connect two sites with WireGuard |
| 🔴 **Expert** | Highly available app across two zones · Prometheus + Grafana alerts to Mattermost · GitOps deploys · incident drills · disaster recovery |

---

## ⚙️ Options

| Option | What it does |
|---|---|
| `--check-only` | Run the hardware check only |
| `--list` | List all components |
| `--only vscode,kubectl` | Install only these |
| `--skip surfshark,obs` | Install everything except these |
| `--cpu-encoder` | Record with x264 instead of Intel QuickSync |
| `--no-firewall` | Install the firewall tools but leave the firewall off |
| `--yes` | Don't ask for confirmation |

<details>
<summary><b>All component names</b></summary>

<br>

`base` · `flatpak` · `network` · `firewall` · `vscode` · `awscli` · `gcloud` · `terraform` · `ansible` · `docker` · `virtualbox` · `kubectl` · `helm` · `gh` · `claude-code` · `kooha` · `mattermost` · `onlyoffice` · `vlc` · `surfshark` · `obs`

</details>

---

## 🎬 OBS recording setup

OBS is configured for YouTube exactly as tuned and tested on the reference machine:

| | Setting |
|---|---|
| 🎞️ **Video** | 1920×1080 at 60 fps |
| ⚡ **Encoder** | Intel QuickSync H.264, CQP 20 (x264 CRF 17 without an Intel GPU) |
| 🔊 **Audio** | 320 kbps AAC, 48 kHz |
| 🎙️ **Mic** | RNNoise → Gain +15.5 dB → Compressor 4:1 → Limiter −1 dB (about −17 LUFS) |
| 📷 **Webcam** | NexiGo N960E, MJPEG 1080p60, no buffering (real-time, in lip sync) |
| 💾 **Files** | Hybrid MP4 (crash-safe) in `~/Videos` |

> [!IMPORTANT]
> The OBS config in `obs/` contains **no** logins, stream keys or passwords.

Full details and the problems these settings fix are in the [OBS repo](https://github.com/learnlinuxforwork/OBS).

---

## 🖥️ Reference hardware

Everything was tuned and tested on:

| Part | Details |
|---|---|
| 💻 Laptop | Clevo NS5x/NS7xPU chassis |
| 🧠 CPU | Intel Core i5-1240P (12th gen, 16 threads) |
| 🎨 GPU | Intel Iris Xe (integrated) |
| 🧮 RAM | 64 GB |
| 💾 Storage | 231 GB NVMe |
| 🖥️ Display | 1920×1080 @ 60 Hz |
| 📷 Webcam + mic | NexiGo N960E FHD (USB `3443:960e`) |

<details>
<summary><b>📁 Repo layout</b></summary>

<br>

```text
Linux-Engineer/
├── install.sh            ← run this
├── lib/
│   ├── common.sh         logging and package helpers
│   ├── preflight.sh      hardware and OS check
│   ├── ubuntu.sh         Ubuntu 26.04 installers
│   ├── rhel.sh           RHEL 10.2 and Rocky Linux 10 installers
│   ├── nixos.sh          NixOS 26.05: installs the module and rebuilds
│   └── apps.sh           installers shared by Ubuntu, RHEL and Rocky
├── nixos/
│   └── linux-engineer.nix    the NixOS module
└── obs/
    ├── obs-config-backup-…-nosecrets.tar.gz
    └── restore-config.sh
```

</details>

---

## 👥 Contributors

| Contributor | Role |
|---|---|
| **Shea's Tech** · [@sheastech](https://github.com/sheastech) | Owner and maintainer, hardware testing |
