# NixOS 26.05 installer. Sourced by install.sh.
#
# NixOS is declarative: instead of installing packages one by one, this
# installs nixos/linux-engineer.nix as a NixOS module, enables the chosen
# components in /etc/nixos/linux-engineer-settings.nix, and rebuilds.

NIXOS_DIR=/etc/nixos

nixos_settings() {
    local c list=""
    for c in "${COMPONENTS[@]}"; do
        component_enabled "$c" && list+=" \"$c\""
    done
    cat <<EOF
# Written by Linux-Engineer install.sh - rerun it, or edit and run
# \`sudo nixos-rebuild switch\`.
{
  linuxEngineer = {
    user = "$USER";
    components = [$list ];
    enableFirewall = $([ "${ENABLE_FIREWALL:-1}" = 1 ] && echo true || echo false);
    cpuEncoder = $([ "${CPU_ENCODER:-0}" = 1 ] && echo true || echo false);
  };
}
EOF
}

# Add ./linux-engineer.nix to the imports list next to ./hardware-configuration.nix.
nixos_add_import() {
    local conf="$NIXOS_DIR/configuration.nix"
    [ -f "$conf" ] || { warn "No $conf - import $NIXOS_DIR/linux-engineer.nix in your config by hand."; return 1; }
    if grep -q 'linux-engineer\.nix' "$conf"; then
        info "configuration.nix already imports linux-engineer.nix"
        return 0
    fi
    if ! grep -q '\./hardware-configuration\.nix' "$conf"; then
        warn "Couldn't find ./hardware-configuration.nix in the imports of $conf."
        warn "Add ./linux-engineer.nix to its imports list by hand, then rerun."
        return 1
    fi
    sudo sed -i '0,/\.\/hardware-configuration\.nix/s##./hardware-configuration.nix ./linux-engineer.nix#' "$conf"
    info "Added ./linux-engineer.nix to the imports in $conf"
}

nixos_rebuild() {
    local tmp backup
    backup="$NIXOS_DIR/configuration.nix.before-linux-engineer-$(date +%Y%m%d-%H%M%S)"
    tmp=$(mktemp)
    nixos_settings > "$tmp"
    info "Components: $(grep -o '"[a-z-]*"' "$tmp" | grep -v "\"$USER\"" | tr -d '"' | tr '\n' ' ')"
    sudo install -m 0644 "$REPO_DIR/nixos/linux-engineer.nix" "$NIXOS_DIR/linux-engineer.nix"
    sudo install -m 0644 "$tmp" "$NIXOS_DIR/linux-engineer-settings.nix"
    rm -f "$tmp"
    [ -f "$NIXOS_DIR/configuration.nix" ] && sudo cp "$NIXOS_DIR/configuration.nix" "$backup"
    nixos_add_import
    if [ -f "$NIXOS_DIR/flake.nix" ]; then
        warn "Flake-based config found: make sure your flake imports configuration.nix (or linux-engineer.nix),"
        warn "and 'git add' the new files if /etc/nixos is a git repo."
    fi
    if ! sudo nixos-rebuild switch; then
        if [ -f "$backup" ]; then
            sudo cp "$backup" "$NIXOS_DIR/configuration.nix"
            warn "nixos-rebuild failed - restored your previous configuration.nix"
        fi
        return 1
    fi
}

# OBS itself comes from the NixOS module; this restores the tested settings.
nixos_obs() {
    local args=("$HOME/.config/obs-studio")
    [ "${CPU_ENCODER:-0}" = 1 ] && args+=(--cpu-encoder)
    if have python3; then
        "$REPO_DIR/obs/restore-config.sh" "${args[@]}"
    else
        nix-shell -p python3 --run "$(printf '%q ' "$REPO_DIR/obs/restore-config.sh" "${args[@]}")"
    fi
}
