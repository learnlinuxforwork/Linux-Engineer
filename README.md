<div align="center">

# 🐧 Linux-Engineer

**One script that turns a fresh Linux install into a ready-to-work desktop for a DevOps or Linux systems engineer.**

Cloud · Containers · Networking · Remote access · Screen recording

![Ubuntu 26.04 LTS](https://img.shields.io/badge/Ubuntu-26.04_LTS-E95420?logo=ubuntu&logoColor=white)
![Rocky Linux 10](https://img.shields.io/badge/Rocky_Linux-10-10B981?logo=rockylinux&logoColor=white)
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

| | Operating system | Edition |
|:-:|---|---|
| ✅ | **Ubuntu 26.04 LTS** | Desktop |
| ✅ | **Rocky Linux 10.x** | Workstation, or Server with GUI |

> [!NOTE]
> Other distros, older versions and non-x86_64 machines are stopped by the hardware check before anything is installed.

---

## 🚀 Quick start

> [!TIP]
> Plug in your webcam first. Run everything as your **normal user**, not root.

**1. Install git**

```bash
sudo apt install -y git      # Ubuntu
```
```bash
sudo dnf install -y git      # Rocky Linux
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

## 🧰 What you get

| | Category | Tools |
|:-:|---|---|
| ☁️ | **Cloud** | AWS CLI v2 · Google Cloud CLI (`gcloud`) |
| 🏗️ | **Infrastructure as code** | Terraform · Ansible |
| 🐳 | **Containers & Kubernetes** | Docker (Podman on Rocky) · kubectl · Helm |
| 🧑‍💻 | **Development** | Visual Studio Code · Claude Code · Git · GitHub CLI |
| 🌐 | **Networking** | nmap · Wireshark · tcpdump · mtr · traceroute · iperf3 · dig · whois · netcat · ethtool |
| 🔒 | **VPN & security** | Surfshark · WireGuard · OpenVPN · firewall with GUI (Gufw / firewall-config) |
| 🖥️ | **Remote access** | SSH · sshfs · mosh · Remmina (RDP/VNC) |
| 📊 | **Monitoring** | btop · htop |
| 💬 | **Chat & office** | Mattermost · ONLYOFFICE |
| 🎬 | **Media & recording** | OBS Studio (pre-configured) · Kooha · VLC |
| ⌨️ | **Command line** | build tools · jq · tmux · vim · neovim · ripgrep · fd · bat · tree · rsync · pipx · ShellCheck |

<details>
<summary><b>📦 Where each tool comes from (Ubuntu vs Rocky)</b></summary>

<br>

| Tool | Ubuntu 26.04 | Rocky Linux 10 |
|---|---|---|
| Visual Studio Code | Microsoft repo | Microsoft repo |
| Claude Code | Official installer | Official installer |
| AWS CLI v2 | Official installer | Official installer |
| Google Cloud CLI | Google repo | Google's official archive in `/opt` |
| Terraform | HashiCorp repo | HashiCorp repo |
| Ansible | Ubuntu | `ansible-core` |
| Containers | Docker CE + Compose (Docker repo) | Podman + `docker` command + podman-compose |
| kubectl | Kubernetes repo (latest stable) | Kubernetes repo (latest stable) |
| Helm | Official installer | Official installer |
| GitHub CLI | GitHub repo | GitHub repo |
| Surfshark | Surfshark's official repo | Surfshark's official Snap |
| Firewall | ufw + **Gufw**, turned on | firewalld + **firewall-config**, turned on |
| Remmina | Ubuntu | Flathub |
| Mattermost · ONLYOFFICE · Kooha | Flathub | Flathub |
| VLC | Ubuntu | Flathub |
| OBS Studio | OBS PPA + Intel drivers | Flathub + Intel VA-API extension |
| Everything else | Ubuntu | Rocky / EPEL |

</details>

<details>
<summary><b>🤔 Why Rocky Linux gets a few different tools</b></summary>

<br>

- **Firewall:** Gufw needs ufw, which conflicts with firewalld, the firewall Rocky ships and enables. Rocky gets firewalld's own GUI, **firewall-config**.
- **Docker:** Docker CE's install steps remove Rocky's built-in Podman. Podman runs the same images, and `podman-docker` gives you the `docker` command.
- **Google Cloud CLI:** Google's RPM signing key fails Rocky 10's stricter key checks, so the script installs Google's official archive into `/opt/google-cloud-sdk` instead of turning off signature checks. Update it with `sudo gcloud components update`.
- **Surfshark:** there's no Surfshark RPM package. Surfshark publishes its app as a Snap, so the script installs `snapd` from EPEL.

</details>

---

## 🔍 Hardware check

Before installing anything, the script checks the machine:

- ❌ **stops** the install
- ⚠️ **warns** and asks before continuing

| Check | ❌ Stops if | ⚠️ Warns if |
|---|---|---|
| Operating system | not Ubuntu 26.04 / Rocky 10 | |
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

**1. Log out and back in.** This turns on your new `docker` and `wireshark` group access.

**2. Sign in to your tools:**

| Tool | Command |
|---|---|
| AWS | `aws configure` |
| Google Cloud | `gcloud init` |
| GitHub | `gh auth login` |
| Claude Code | `claude` |
| Surfshark | open the app and log in |

**3. Finish OBS setup:**
- connect YouTube under **Settings → Stream**
- pick your screen in the **Screen Capture** source

---

## 🎯 Task path: beginner to expert

New to some of these tools? **[TASKS.md](TASKS.md)** has 41 hands-on tasks that use them, from your first terminal commands to running production systems. Each task has a checkbox and a clear **✔ Done when** line.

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

`base` · `flatpak` · `network` · `firewall` · `vscode` · `awscli` · `gcloud` · `terraform` · `ansible` · `docker` · `kubectl` · `helm` · `gh` · `claude-code` · `kooha` · `mattermost` · `onlyoffice` · `vlc` · `surfshark` · `obs`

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
│   ├── rocky.sh          Rocky Linux 10 installers
│   └── apps.sh           installers shared by both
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
