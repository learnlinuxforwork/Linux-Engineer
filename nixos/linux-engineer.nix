# Linux Engineer desktop for NixOS 26.05.
#
# install.sh copies this file to /etc/nixos/, writes
# /etc/nixos/linux-engineer-settings.nix next to it, adds
# ./linux-engineer.nix to the imports in configuration.nix, then runs
# `nixos-rebuild switch`. You can also import it by hand and set the
# linuxEngineer.* options yourself.
{ config, lib, pkgs, ... }:

let
  cfg = config.linuxEngineer;
  on = c: lib.elem c cfg.components;
  allComponents = [
    "base" "flatpak" "network" "firewall" "vscode" "awscli" "gcloud" "terraform"
    "ansible" "docker" "virtualbox" "kubectl" "helm" "gh" "claude-code" "kooha" "mattermost"
    "onlyoffice" "vlc" "surfshark" "obs"
    # Handled by hardware/clevo-keyboard-backlight.sh, which tells Clevo owners
    # to set hardware.tuxedo-drivers.enable; nothing to do here.
    "kbd-backlight"
  ];
in
{
  imports = lib.optional (builtins.pathExists ./linux-engineer-settings.nix) ./linux-engineer-settings.nix;

  options.linuxEngineer = {
    user = lib.mkOption {
      type = lib.types.str;
      description = "Your login name; added to the docker, wireshark and vboxusers groups.";
    };
    components = lib.mkOption {
      type = lib.types.listOf (lib.types.enum allComponents);
      default = allComponents;
      description = "Which parts of the Linux Engineer desktop to enable.";
    };
    enableFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Turn on the NixOS firewall (blocks incoming connections).";
    };
    virtualboxExtensionPack = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Add Oracle's unfree Extension Pack (USB 2/3 passthrough). Off by default:
        the NixOS wiki notes it causes frequent recompilation.
      '';
    };
    cpuEncoder = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Skip the Intel GPU media drivers (no Intel GPU; OBS records with x264).";
    };
  };

  config = lib.mkMerge [
    {
      # Only the unfree packages this module installs.
      nixpkgs.config.allowUnfreePredicate = pkg:
        lib.elem (lib.getName pkg) ([ "vscode" "terraform" "claude-code" ]
          ++ lib.optionals cfg.virtualboxExtensionPack [ "virtualbox-extpack" ]);
    }

    (lib.mkIf (on "base") {
      environment.systemPackages = with pkgs; [
        git curl wget jq tmux vim neovim ripgrep fd bat tree unzip zip rsync
        gnumake gcc python3 pipx shellcheck openssl htop btop v4l-utils
      ];
    })

    (lib.mkIf (on "flatpak") {
      services.flatpak.enable = true;
    })

    (lib.mkIf (on "network") {
      environment.systemPackages = with pkgs; [
        nmap tcpdump traceroute iperf3 dnsutils whois netcat-openbsd ethtool
        wireguard-tools openvpn sshfs remmina
      ];
      programs.wireshark = { enable = true; package = pkgs.wireshark; };
      programs.mtr.enable = true;
      programs.mosh.enable = true;
      networking.networkmanager.plugins =
        lib.mkIf config.networking.networkmanager.enable [ pkgs.networkmanager-openvpn ];
      users.users.${cfg.user}.extraGroups = [ "wireshark" ];
    })

    (lib.mkIf (on "firewall") {
      networking.firewall.enable = cfg.enableFirewall;
    })

    (lib.mkIf (on "vscode")      { environment.systemPackages = [ pkgs.vscode ]; })
    (lib.mkIf (on "awscli")      { environment.systemPackages = [ pkgs.awscli2 ]; })
    (lib.mkIf (on "gcloud")      { environment.systemPackages = [ pkgs.google-cloud-sdk ]; })
    (lib.mkIf (on "terraform")   { environment.systemPackages = [ pkgs.terraform ]; })
    (lib.mkIf (on "ansible")     { environment.systemPackages = [ pkgs.ansible ]; })

    # From the NixOS wiki (https://wiki.nixos.org/wiki/VirtualBox): enable the
    # host module and add the user to vboxusers. Don't also put virtualbox in
    # environment.systemPackages - that breaks driver access.
    (lib.mkIf (on "virtualbox") {
      virtualisation.virtualbox.host.enable = true;
      virtualisation.virtualbox.host.enableExtensionPack = cfg.virtualboxExtensionPack;
      users.extraGroups.vboxusers.members = [ cfg.user ];
    })

    (lib.mkIf (on "kubectl")     { environment.systemPackages = [ pkgs.kubectl ]; })
    (lib.mkIf (on "helm")        { environment.systemPackages = [ pkgs.kubernetes-helm ]; })
    (lib.mkIf (on "gh")          { environment.systemPackages = [ pkgs.gh ]; })
    (lib.mkIf (on "claude-code") { environment.systemPackages = [ pkgs.claude-code ]; })
    (lib.mkIf (on "kooha")       { environment.systemPackages = [ pkgs.kooha ]; })
    (lib.mkIf (on "mattermost")  { environment.systemPackages = [ pkgs.mattermost-desktop ]; })
    (lib.mkIf (on "onlyoffice")  { environment.systemPackages = [ pkgs.onlyoffice-desktopeditors ]; })
    (lib.mkIf (on "vlc")         { environment.systemPackages = [ pkgs.vlc ]; })

    (lib.mkIf (on "docker") {
      virtualisation.docker.enable = true;
      environment.systemPackages = [ pkgs.docker-compose ];
      users.users.${cfg.user}.extraGroups = [ "docker" ];
    })

    # Surfshark has no NixOS package: connect with Surfshark's manual
    # WireGuard or OpenVPN configs through NetworkManager instead.
    (lib.mkIf (on "surfshark") {
      environment.systemPackages = with pkgs; [ wireguard-tools openvpn ];
      networking.networkmanager.plugins =
        lib.mkIf config.networking.networkmanager.enable [ pkgs.networkmanager-openvpn ];
    })

    # nixpkgs' OBS is built with QuickSync (QSV) and FDK AAC, matching the
    # tested Ubuntu settings; QSV needs the Intel media driver and VPL runtime.
    (lib.mkIf (on "obs") {
      programs.obs-studio.enable = true;
      hardware.graphics = lib.mkIf (!cfg.cpuEncoder) {
        enable = true;
        extraPackages = with pkgs; [ intel-media-driver vpl-gpu-rt ];
      };
      environment.systemPackages = [ pkgs.libva-utils ];
    })
  ];
}
