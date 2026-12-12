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

## 📜 License and terms

> [!NOTE]
> **This repository is public.** Anyone can download and run it, with no GitHub account needed.
>
> - **License:** [GNU AGPL v3.0 or later](LICENSE). See also [learnlinuxforwork.com/license](https://learnlinuxforwork.com/license).
> - **Terms and conditions:** by using this project you agree to the [Learn Linux for Work terms](https://learnlinuxforwork.com/terms).
> - **Questions:** contact **Shea's Tech** at [school@sheastech.io](mailto:school@sheastech.io), or [open an issue](https://github.com/learnlinuxforwork/Linux-Engineer/issues).
> - **Support:** [Support Learn Linux for Work](https://pay.sheastech.io/b/aEU039dindBv6UU14l). An open source project of Shea's Tech, LLC.
> - **Links:** [Learn Linux for Work Linktree](https://linktr.ee/learnlinuxforwork) · [Shea's Tech Linktree](https://linktr.ee/sheastech)

---

## 📑 Contents

- [Supported systems](#-supported-systems)
- [Before you start](#-before-you-start)
- [Quick start](#-quick-start)
- [Step-by-step guide](#-step-by-step-guide)
- [How NixOS is different](#%EF%B8%8F-how-nixos-is-different)
- [What you get](#-what-you-get)
- [Hardware check](#-hardware-check)
- [After installing](#-after-installing)
- [Task path: beginner to expert](#-task-path-beginner-to-expert)
- [Options](#%EF%B8%8F-options)
- [OBS recording setup](#-obs-recording-setup)
- [Clevo keyboard backlight and colours](#%EF%B8%8F-clevo-keyboard-backlight-and-colours)
- [Troubleshooting](#-troubleshooting)
- [Updating and uninstalling](#-updating-and-uninstalling)
- [Where to buy a laptop with Linux pre-installed](#-where-to-buy-a-laptop-with-linux-pre-installed)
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

## 📋 Before you start

Check these off before you run the installer:

- [ ] A **fresh, fully updated** install of a supported system (see the table above)
- [ ] A **normal user account with sudo**. Don't run the script as root
- [ ] At least **8 GB RAM**, **4 CPU threads** and **30 GB free disk** (16 GB RAM and 60 GB disk recommended)
- [ ] A **wired or stable Wi-Fi connection**. The install downloads several GB
- [ ] **Virtualization (VT-x / AMD-V) turned on** in your UEFI/BIOS if you want VirtualBox VMs
- [ ] **Your webcam and mic plugged in** if you want OBS set up for them
- [ ] **30 to 60 minutes**, depending on your internet speed

Update the system first, then reboot:

```bash
sudo apt update && sudo apt full-upgrade -y && sudo reboot      # Ubuntu
```
```bash
sudo dnf upgrade -y && sudo reboot                              # RHEL or Rocky Linux
```
```bash
sudo nixos-rebuild switch --upgrade && sudo reboot              # NixOS
```

---

## 🚀 Quick start

> [!TIP]
> Plug in your webcam first. Run everything as your **normal user**, not root.

Open a terminal and paste the lines for your system.

**Ubuntu 26.04**

```bash
sudo apt install -y git
git clone https://github.com/learnlinuxforwork/Linux-Engineer.git ~/Linux-Engineer
cd ~/Linux-Engineer && ./install.sh
```

**RHEL 10.2 or Rocky Linux 10**

```bash
sudo dnf install -y git
git clone https://github.com/learnlinuxforwork/Linux-Engineer.git ~/Linux-Engineer
cd ~/Linux-Engineer && ./install.sh
```

**NixOS 26.05**

```bash
nix-shell -p git --run "git clone https://github.com/learnlinuxforwork/Linux-Engineer.git ~/Linux-Engineer"
cd ~/Linux-Engineer && ./install.sh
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

## 🧭 Step-by-step guide

New to Linux or the terminal? Follow these steps in order.

**1. Open a terminal.** Press <kbd>Ctrl</kbd> + <kbd>Alt</kbd> + <kbd>T</kbd>, or open **Activities** and search for *Terminal*.

**2. Install git** (the tool that downloads this project):

```bash
sudo apt install -y git      # Ubuntu
```
```bash
sudo dnf install -y git      # RHEL or Rocky Linux
```

On NixOS, skip this step and use `nix-shell -p git` in the next one.

**3. Download the project** into your home folder:

```bash
git clone https://github.com/learnlinuxforwork/Linux-Engineer.git ~/Linux-Engineer
cd ~/Linux-Engineer
```

No git? Download the ZIP instead: **[Linux-Engineer-main.zip](https://github.com/learnlinuxforwork/Linux-Engineer/archive/refs/heads/main.zip)**, then:

```bash
cd ~/Downloads && unzip Linux-Engineer-main.zip && cd Linux-Engineer-main
```

**4. Check your machine first** (installs nothing):

```bash
./install.sh --check-only
```

Fix anything marked `[FAIL]`. Items marked `[WARN]` are fine to continue with.

**5. See what will be installed** (optional):

```bash
./install.sh --list
```

To leave something out, use `--skip`, for example `./install.sh --skip surfshark,obs`. See [Options](#%EF%B8%8F-options).

**6. Run the installer:**

```bash
./install.sh
```

Type your password when asked (nothing shows on screen while you type; that's normal). Leave the terminal open until the summary prints.

**7. Read the summary.** Anything that failed is listed at the end. Retry it with `./install.sh --only <name>`, and check the log in your home folder (`~/linux-engineer-install-<date>.log`).

**8. Log out and back in**, then follow [After installing](#-after-installing).

> [!NOTE]
> `Permission denied` when running `./install.sh`? Run `chmod +x install.sh` once, or start it with `bash install.sh`.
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
| 💡 | **Clevo laptops** | Keyboard backlight driver · `kbd-color` to switch keyboard colours |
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
| Keyboard backlight | | never (on Clevo laptops it only reports whether the driver is loaded) |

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

`base` · `flatpak` · `network` · `firewall` · `vscode` · `awscli` · `gcloud` · `terraform` · `ansible` · `docker` · `virtualbox` · `kubectl` · `helm` · `gh` · `claude-code` · `kooha` · `mattermost` · `onlyoffice` · `vlc` · `surfshark` · `obs` · `kbd-backlight`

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

## ⌨️ Clevo keyboard backlight and colours

Clevo laptops (also sold as TUXEDO, System76, Schenker/XMG, PCSpecialist, Eluktronics and others) light the keyboard through Clevo's firmware interface. The stock Linux kernel has no driver for it, so after a fresh install **the keyboard stays dark** and there's no backlight control.

`install.sh` fixes this automatically (the `kbd-backlight` step). Non-Clevo laptops skip the step. You can also run the fix on its own:

```bash
./hardware/clevo-keyboard-backlight.sh
```

It:

1. Detects a Clevo laptop by its firmware interface (WMI GUID `ABBC0F6D-…`) and checks for a keyboard backlight device.
2. If the backlight is missing, installs TUXEDO's open-source [tuxedo-drivers](https://gitlab.com/tuxedocomputers/development/packages/tuxedo-drivers) (only the keyboard modules) with **DKMS**. It builds the driver for every kernel you can boot, including the older fallback kernel in the boot menu, and DKMS rebuilds it automatically for each new kernel.
3. Handles **Secure Boot**: DKMS signs the driver with your distro's MOK key. If that key isn't enrolled yet, the script asks you for a one-time password. After a reboot, pick **Enroll MOK** on the blue screen, enter that password, and run the script again.
4. Turns the backlight on, and on RGB keyboards lets you change colours without sudo. The same script handles colours too, and it installs a copy of itself as the **`kbd-color`** command so you can switch colours from any folder.

### 🎨 Choosing a colour

| Command | What it does |
|---|---|
| `kbd-color` | Shows a numbered menu of colours |
| `kbd-color purple` | Sets a colour by name |
| `kbd-color '#B400FF'` | Sets any colour by hex code |
| `kbd-color 180 0 255` | Sets any colour by red, green and blue (0–255) |
| `kbd-color next` / `kbd-color prev` | Steps through the colour list |
| `kbd-color current` | Shows the current colour |
| `kbd-color list` | Lists the colour names and values |
| `kbd-color restore` | Puts back your last colour (runs automatically at login) |
| `kbd-color --help` | Shows all of these commands |

`kbd-color` is the same script, so each command also works through it directly, e.g. `./hardware/clevo-keyboard-backlight.sh color purple` or `./hardware/clevo-keyboard-backlight.sh next`.

**The 12 named colours** (the number is its place in the `kbd-color` menu; `next` and `prev` step through them in this order):

| # | Name | R G B | Hex |
|:-:|---|---|---|
| 1 | `white` | `255 255 255` | `#FFFFFF` |
| 2 | `red` | `255 0 0` | `#FF0000` |
| 3 | `orange` | `255 80 0` | `#FF5000` |
| 4 | `yellow` | `255 200 0` | `#FFC800` |
| 5 | `green` | `0 255 0` | `#00FF00` |
| 6 | `teal` | `0 255 120` | `#00FF78` |
| 7 | `cyan` | `0 255 255` | `#00FFFF` |
| 8 | `blue` | `0 0 255` | `#0000FF` |
| 9 | `violet` | `120 0 255` | `#7800FF` |
| 10 | `purple` | `180 0 255` | `#B400FF` |
| 11 | `magenta` | `255 0 255` | `#FF00FF` |
| 12 | `pink` | `255 0 120` | `#FF0078` |

Any other colour works too: give its hex code or R G B numbers.

Your last colour comes back every time you log in. To switch colours from the keyboard, add a shortcut. **Super+K** then steps to the next colour:

```bash
./hardware/clevo-keyboard-backlight.sh --shortcut                  # Super+K
./hardware/clevo-keyboard-backlight.sh --shortcut '<Super><Alt>k'  # or your own keys
```

Brightness is separate from colour: use your keyboard's **Fn** backlight keys or the keyboard brightness slider in your desktop's settings.

| Option | What it does |
|---|---|
| `--check` | Report only: Clevo or not, driver loaded, current colour, and any installed kernel the driver isn't built for |
| `--color purple` | Fix if needed, then set the colour |
| `--shortcut [KEY]` | Add the next-colour shortcut (GNOME) |
| `--brightness N` | Set brightness 0–255 |
| `--uninstall` | Remove the driver, `kbd-color` and the shortcut |

> [!NOTE]
> On NixOS the script prints the one line to add instead: `hardware.tuxedo-drivers.enable = true;`. White-only Clevo keyboards get the driver and brightness control, but no colour choice.

---

## 🛠️ Troubleshooting

| Problem | Fix |
|---|---|
| `Permission denied` running `./install.sh` | `chmod +x install.sh`, or run `bash install.sh` |
| The hardware check stops the install | Read the `[FAIL]` line. Most are fixed by using a supported OS, adding RAM or disk, or running as a normal user with sudo |
| `This system is not registered` (RHEL) | `sudo rhc connect` or `sudo subscription-manager register`, then rerun |
| One tool failed, the rest worked | `./install.sh --only <name>` (names from `./install.sh --list`) |
| Another package manager is running (`Could not get lock`) | Wait for system updates to finish, then rerun |
| `docker: permission denied` | Log out and back in so your new group access takes effect |
| VirtualBox VMs won't start | See the VirtualBox notes under [After installing](#-after-installing) |
| No webcam picture in OBS | Plug the webcam in, then rerun `./install.sh --only obs` |
| Clevo keyboard won't light up | `./hardware/clevo-keyboard-backlight.sh` (see [Clevo keyboard backlight](#%EF%B8%8F-clevo-keyboard-backlight-and-colours)) |

Still stuck? [Open an issue](https://github.com/learnlinuxforwork/Linux-Engineer/issues) and attach the log file from your home folder (`~/linux-engineer-install-<date>.log`). Check it for anything private before you post it.

---

## 🔄 Updating and uninstalling

**Get the newest version of this project and rerun it** (the installer uses your normal package managers, so it's safe to run again):

```bash
cd ~/Linux-Engineer && git pull && ./install.sh
```

**Keep your tools up to date** with your normal system updates: `sudo apt update && sudo apt upgrade` (Ubuntu), `sudo dnf upgrade` (RHEL/Rocky), or `sudo nixos-rebuild switch --upgrade` (NixOS).

**Uninstalling:** the tools are ordinary system packages, so remove any of them with your package manager (`sudo apt remove …`, `sudo dnf remove …`, `flatpak uninstall …`). On NixOS, remove `./linux-engineer.nix` from the `imports` in `/etc/nixos/configuration.nix` and run `sudo nixos-rebuild switch`.

---

## 🛒 Where to buy a laptop with Linux pre-installed

Don't want to install Linux yourself? These vendors sell laptops that arrive with Linux **already installed at the factory or shop**. Every vendor below was checked against its own website in December 2026.

> [!NOTE]
> This list only includes vendors that **ship laptops with Linux installed**. Vendors that only sell "Linux-compatible" laptops, ship with no OS, or ship Windows for you to replace are left out. Offers change by model and country, so check the OS option on the order page before you buy.

### 🐧 Linux-first laptop makers

Linux is the standard choice, and the hardware is picked to work with it.

| Vendor | Based in | Linux it ships with |
|---|---|---|
| [System76](https://system76.com/) | 🇺🇸 USA | Pop!_OS or Ubuntu |
| [TUXEDO Computers](https://www.tuxedocomputers.com/) | 🇩🇪 Germany | TUXEDO OS, Ubuntu, Kubuntu and others |
| [Laptop With Linux](https://laptopwithlinux.com/) | 🇳🇱 Netherlands | Ubuntu, Linux Mint, Fedora and more |
| [Purism](https://puri.sm/) | 🇺🇸 USA | PureOS (Librem laptops) |
| [Slimbook](https://slimbook.com/) | 🇪🇸 Spain | Slimbook OS, Ubuntu, Kubuntu, Fedora, Debian, Linux Mint, openSUSE, Manjaro and more |
| [Star Labs](https://starlabs.systems/) | 🇬🇧 UK | Ubuntu, Linux Mint, elementary OS, Manjaro, MX Linux, Zorin OS and more |
| [Kubuntu Focus](https://kfocus.org/) | 🇺🇸 USA | Kubuntu (Kubuntu Focus Suite) |
| [Juno Computers](https://junocomputers.com/) | 🇬🇧 UK / 🇺🇸 USA | Ubuntu |
| [Entroware](https://www.entroware.com/) | 🇬🇧 UK | Ubuntu |
| [NovaCustom](https://novacustom.com/) | 🇳🇱 Netherlands | Linux of your choice (also open-source Dasharo firmware) |
| [MALIBAL](https://www.malibal.com/) | 🇺🇸 USA | Ubuntu, Kubuntu, Linux Mint and others |
| [MNT Research](https://mntre.com/) | 🇩🇪 Germany | Debian (open-hardware MNT Reform laptops) |
| [Pine64](https://pine64.org/) | 🇭🇰 Hong Kong | Manjaro (Pinebook Pro, ARM) |

### 🏢 Big brands with a Linux option

These sell mostly Windows laptops, but you can pick Linux on **selected models** when you order.

| Vendor | Linux it ships with | Where to look |
|---|---|---|
| [Lenovo](https://www.lenovo.com/us/en/d/linux-laptops-desktops/) | Ubuntu or Fedora on selected ThinkPads | Linux laptops page, then the OS option when you configure |
| [Dell](https://www.dell.com/en-us/shop/laptop-computers/scr/laptop/appref=ubuntu-operating-system) | Ubuntu on selected models | Ubuntu filter in Dell's laptop store |
| [Framework](https://frame.work/laptop13pro) | Ubuntu on the pre-built Framework Laptop 13 Pro | Choose Ubuntu instead of Windows 11 when you order (the DIY Edition ships with no OS) |

### 🛠️ Shops that install Linux for you

Smaller shops that sell laptops with the Linux distro of your choice installed and tested before shipping.

| Vendor | Based in | Linux it ships with |
|---|---|---|
| [ThinkPenguin](https://www.thinkpenguin.com/) | 🇺🇸 USA | Linux Mint by default, or another distro on request |
| [The Linux Laptop Company](https://thelinuxlaptop.com/) | 🇺🇸 USA | Your choice of distro |
| [LinuxNow](https://www.linuxnow.com.au/) | 🇦🇺 Australia | Your choice of distro |
| [Linuxlaptop.be](https://www.linuxlaptop.be/) | 🇧🇪 Belgium | Your choice of distro |
| [Sendero Linux](https://senderolinux.com/) | 🇺🇸 USA | Fedora Silverblue (refurbished business laptops) |

<details>
<summary><b>🚫 Checked but not listed</b></summary>

<br>

- **HP:** no laptops with Linux pre-installed found in its 2026 store.
- **Minifree:** now offers services only and no longer sells laptops.
- **Vikings:** no laptop store found.
- **ZaReason:** closed.
- **Ekimia** and **LinuxCertified:** their sites didn't confirm pre-installed Linux.

Know a vendor that's missing, or one that stopped shipping Linux? [Open an issue](https://github.com/learnlinuxforwork/Linux-Engineer/issues).

</details>

> [!TIP]
> Got a Clevo-based laptop that came **without** Linux (or with Windows)? Install a supported system, then run `./install.sh`. The [Clevo keyboard backlight](#%EF%B8%8F-clevo-keyboard-backlight-and-colours) fix runs automatically.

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
