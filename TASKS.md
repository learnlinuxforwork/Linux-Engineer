<div align="center">

# 🎯 Linux Engineer Task Path

**Practice tasks from beginner to advanced, using the tools this setup installs.**

🟢 Beginner → 🟡 Intermediate → 🟠 Advanced → 🔴 Expert

</div>

---

Work through the levels in order. Each task names the tools it uses and a **✔ Done when** line, so you know when you've finished. Tick the boxes as you go; GitHub saves them when you edit this file in your own fork.

## 📑 Levels

| Level | Focus | You can… |
|---|---|---|
| [🟢 Beginner](#-beginner) | The desktop, the shell, files, processes | find your way around a Linux system and fix simple problems |
| [🟡 Intermediate](#-intermediate) | Networking, services, Git, containers, first cloud steps | run services, troubleshoot networks and use the cloud from the command line |
| [🟠 Advanced](#-advanced) | Infrastructure as code, Kubernetes, automation, security | build and change real infrastructure safely and repeatably |
| [🔴 Expert](#-expert) | Production-grade design, observability, incident response | design, operate and debug systems other people depend on |

---

## 🟢 Beginner

### Get comfortable with the system

- [ ] **Read your own hardware report.** Run `./install.sh --check-only` and explain each line.
  *Tools:* terminal · *✔ Done when:* you can say what each check means and why it matters.
- [ ] **Watch the system work.** Open `btop`, start a large download, and find which process uses the CPU, memory and network.
  *Tools:* btop, htop · *✔ Done when:* you can kill a runaway process from htop.
- [ ] **Find your way around the file system.** Explore `/etc`, `/var/log`, `/home` and `/usr/bin`, and find the config files for SSH and your firewall.
  *Tools:* `ls`, `cd`, `tree`, `bat` · *✔ Done when:* you can explain what lives in each folder.
- [ ] **Search like a pro.** Find every file that mentions "ssh" under `/etc`, and every `.log` file under `/var/log`.
  *Tools:* `ripgrep` (`rg`), `fd` · *✔ Done when:* you've got each answer in a single command.

### Users, permissions and packages

- [ ] **Create a user and a shared folder.** Create a user `devtest` and a group `team`, and make `/srv/shared` writable only by `team`.
  *Tools:* `useradd`, `groupadd`, `chmod`, `chown` · *✔ Done when:* `devtest` can write there and other users can't.
- [ ] **Install, inspect and remove a package.** Install `cowsay`, find which files it added, then remove it cleanly.
  *Tools:* `apt` / `dnf` (on NixOS: `nix-shell -p cowsay` to try it, then compare with adding it to your config) · *✔ Done when:* you can list a package's files before removing it, or explain why NixOS doesn't need to.
- [ ] **Read the logs.** Follow the system journal live while you plug in a USB device or your webcam.
  *Tools:* `journalctl -f`, `dmesg -w` · *✔ Done when:* you can find the line where the device appeared.

### Everyday tools

- [ ] **Set up your editor.** Install the Remote-SSH, Docker, Terraform and YAML extensions in VS Code.
  *Tools:* VS Code · *✔ Done when:* you can open a folder on another machine over SSH.
- [ ] **Build your first virtual machine.** Create a VirtualBox VM, install a second Linux distro in it, and take a snapshot before changing anything.
  *Tools:* VirtualBox · *✔ Done when:* you can break the VM and roll it back with the snapshot.
- [ ] **Use tmux.** Split the terminal into three panes (logs, editor, shell), then detach and reattach.
  *Tools:* tmux · *✔ Done when:* your session survives closing the terminal window.
- [ ] **Record a how-to video.** Record a 2-minute screen walkthrough of one task above.
  *Tools:* OBS (or Kooha) · *✔ Done when:* the video plays in VLC with clear audio and in-sync video.
- [ ] **Turn on the firewall and check it.** Open Gufw (Ubuntu) or firewall-config (RHEL/Rocky), or read `networking.firewall` in your NixOS config, and confirm incoming connections are blocked.
  *Tools:* Gufw / firewall-config / NixOS firewall (`sudo iptables -L` or `sudo nft list ruleset`) · *✔ Done when:* you can explain the default rules.

---

## 🟡 Intermediate

### Networking

- [ ] **Map your local network.** Find every device on your LAN and the ports each one has open.
  *Tools:* `nmap`, `ip`, `ip route` · *✔ Done when:* you have a table of IP → device → open ports.
- [ ] **Follow a packet.** Capture a DNS lookup and an HTTPS connection, and find the TCP handshake.
  *Tools:* Wireshark, `tcpdump`, `dig` · *✔ Done when:* you can point to the SYN, SYN-ACK and ACK packets.
- [ ] **Diagnose a slow connection.** Compare the route and latency to three websites, then measure LAN speed between two machines.
  *Tools:* `mtr`, `traceroute`, `iperf3` · *✔ Done when:* you can say whether the slowdown is local, at your ISP or remote.
- [ ] **Use a VPN and prove it works.** Connect with Surfshark and check that your public IP and DNS servers changed.
  *Tools:* Surfshark, `dig`, `curl ifconfig.me` · *✔ Done when:* there's no DNS leak.

### Remote access

- [ ] **Set up key-based SSH.** Create an Ed25519 key, copy it to a second machine, and turn off password login there.
  *Tools:* `ssh-keygen`, `ssh-copy-id`, `sshd_config` · *✔ Done when:* only your key can log in.
- [ ] **Work remotely without losing your session.** Connect with mosh, mount a remote folder with sshfs, and open a remote desktop.
  *Tools:* mosh, sshfs, Remmina · *✔ Done when:* switching Wi-Fi networks doesn't drop your session.

### Git and services

- [ ] **Use the GitHub workflow.** Create a repo, branch, commit, open a pull request and merge it, all from the terminal.
  *Tools:* Git, `gh` · *✔ Done when:* the PR is merged without opening a browser.
- [ ] **Run and manage a service.** Write a small systemd service that runs a script on boot, and read its logs.
  *Tools:* `systemctl`, `journalctl` · *✔ Done when:* it restarts by itself after you kill it.
- [ ] **Roll back a change (NixOS).** Add a package to `/etc/nixos/linux-engineer-settings.nix` or your config, rebuild, then roll back with `sudo nixos-rebuild switch --rollback` or by picking the older generation at boot.
  *Tools:* `nixos-rebuild`, `nix-env --list-generations --profile /nix/var/nix/profiles/system` · *✔ Done when:* you can move between two system generations and explain what changed.
- [ ] **Register and update RHEL.** On RHEL, check your subscription and repos, then apply only security updates.
  *Tools:* `rhc` / `subscription-manager`, `dnf updateinfo`, `dnf upgrade --security` · *✔ Done when:* you can list which advisories were applied.

### Containers

- [ ] **Run your first containers.** Run nginx, map port 8080, and serve a page you wrote.
  *Tools:* Docker / Podman · *✔ Done when:* `curl localhost:8080` returns your page.
- [ ] **Build an image.** Write a Dockerfile for a small Python app, build it, and keep the image under 100 MB.
  *Tools:* Docker / Podman · *✔ Done when:* the app runs from your image.
- [ ] **Run a multi-container app.** Use Compose to run a web app with a database and a persistent volume.
  *Tools:* Docker Compose / podman-compose · *✔ Done when:* the data survives `down` and `up`.

### First cloud steps

- [ ] **Connect to both clouds.** Set up AWS and Google Cloud credentials and list your resources.
  *Tools:* `aws configure`, `gcloud init` · *✔ Done when:* `aws sts get-caller-identity` and `gcloud config list` show your account.
- [ ] **Host a static site.** Upload a site to an S3 bucket or a Cloud Storage bucket and open it in a browser.
  *Tools:* AWS CLI or gcloud · *✔ Done when:* the URL loads, and you've deleted the bucket afterwards.

---

## 🟠 Advanced

### Infrastructure as code

- [ ] **Build a network with Terraform.** Create a VPC with public and private subnets, a security group and a small VM.
  *Tools:* Terraform, AWS or GCP · *✔ Done when:* `terraform apply` builds it and `terraform destroy` removes all of it.
- [ ] **Store state remotely.** Move Terraform state to a remote bucket with locking, and split the code into modules.
  *Tools:* Terraform · *✔ Done when:* two people could safely run it from different machines.
- [ ] **Configure servers with Ansible.** Write a playbook that hardens SSH, installs packages and creates users on two machines.
  *Tools:* Ansible · *✔ Done when:* a second run reports no changes.

### Kubernetes

- [ ] **Run a local cluster.** Install [kind](https://kind.sigs.k8s.io/) (it isn't part of this setup), start a cluster on Docker/Podman, and deploy an app with a Service and Ingress.
  *Tools:* kind, kubectl, Docker / Podman · *✔ Done when:* the app answers through the Ingress.
- [ ] **Package it with Helm.** Turn your app into a Helm chart with separate settings for dev and prod.
  *Tools:* Helm, kubectl · *✔ Done when:* `helm upgrade` changes the replica count without downtime.
- [ ] **Debug a broken pod.** Break a deployment on purpose (bad image, missing secret, wrong port) and fix it from the events and logs alone.
  *Tools:* `kubectl describe`, `kubectl logs`, `kubectl get events` · *✔ Done when:* you can fix each one in under 5 minutes.

### Automation and security

- [ ] **Add CI to a repo.** Add a GitHub Actions workflow that lints shell scripts and validates Terraform on every pull request.
  *Tools:* `gh`, ShellCheck, Terraform · *✔ Done when:* a bad commit fails the check.
- [ ] **Lock down a server.** Allow only SSH and HTTPS through the firewall, and scan the server to confirm.
  *Tools:* ufw / firewalld / `networking.firewall.allowedTCPPorts` on NixOS, nmap · *✔ Done when:* the scan from outside shows only ports 22 and 443.
- [ ] **Connect two sites with WireGuard.** Join two machines on different networks with a WireGuard tunnel.
  *Tools:* WireGuard, `ip`, Wireshark · *✔ Done when:* they reach each other by private IP, and Wireshark shows only encrypted traffic.
- [ ] **Use AI help well.** Use Claude Code to explain an unfamiliar repo, write a Terraform module and review your own script.
  *Tools:* Claude Code · *✔ Done when:* you've checked and tested every change before keeping it.

---

## 🔴 Expert

- [ ] **Build a highly available app.** Deploy an app across two availability zones behind a load balancer, with autoscaling and a managed database, all in Terraform.
  *✔ Done when:* you can stop one zone's VMs and the app stays up.
- [ ] **Add observability.** Set up metrics, logs and alerts (e.g. Prometheus + Grafana on Kubernetes) with a dashboard for your app.
  *✔ Done when:* an alert fires and reaches Mattermost when the app slows down.
- [ ] **Run a GitOps pipeline.** Make Git the single source of truth: a merge to `main` deploys to the cluster automatically.
  *✔ Done when:* nobody needs `kubectl apply` by hand.
- [ ] **Practice an incident.** Have someone break your system without telling you how, then find and fix it, and write a blameless postmortem.
  *✔ Done when:* the postmortem names the root cause, the timeline and follow-up actions.
- [ ] **Prove you can recover.** Back up a database and cluster config, destroy the environment, and restore it from scratch.
  *✔ Done when:* you've measured how long recovery takes and how much data was lost.
- [ ] **Control cloud costs.** Tag every resource, set budget alerts in AWS and GCP, and find three ways to cut costs.
  *✔ Done when:* each resource can be traced to an owner and a monthly cost.
- [ ] **Teach it.** Record a polished tutorial of one advanced task in OBS and share it with your team or on YouTube.
  *✔ Done when:* someone else completes the task using only your video.

---

> [!CAUTION]
> Cloud tasks can cost money. Use free-tier resources, set a budget alert first, and **always destroy what you create** when you finish a task.

<div align="center">

[⬅ Back to the README](README.md)

</div>
