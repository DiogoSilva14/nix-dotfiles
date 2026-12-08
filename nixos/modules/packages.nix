{ config, pkgs, ... }:
let
  rebuild = pkgs.writeTextFile {
    name = "rebuild";
    destination = "/bin/rebuild";
    executable = true;

    text = ''
      sudo nixos-rebuild switch --flake ~/nix-dotfiles#$(hostname)
    '';
  };
  rebuildEncrypt = pkgs.writeTextFile {
    name = "rebuildEncrypt";
    destination = "/bin/rebuildEncrypt";
    executable = true;

    text = ''
      sudo nixos-rebuild switch --flake ~/nix-dotfiles#$(hostname) && luksCryptenroller
    '';
  };
  luksCryptenroller = pkgs.writeTextFile {
    name = "luksCryptenroller";
    destination = "/bin/luksCryptenroller";
    executable = true;

    text = let
      luksDevice01 = "/dev/disk/by-label/NIXLUKS";
      luksDevice02 = "/dev/disk/by-uuid/e8b9159c-8144-486b-8563-60981a256288";
    in ''
      sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=0+2+7+12 ${luksDevice01} \
        --unlock-key-file=${config.sops.secrets.root-luks.path}

      if [ -e "${luksDevice02}" ]; then
        sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=0+2+7+12 ${luksDevice02} \
          --unlock-key-file=${config.sops.secrets.hdd-luks.path}
      fi
    '';
  };
in
{
  environment.systemPackages = with pkgs; [
    # CLI
    wget
    git
    ripgrep
    btop
    screen
    socat
    rkdeveloptool
    sops
    neomutt
    b4
    nvtopPackages.intel

    # Dev
    distrobox
    opencode

    # Other
    rebuild
    rebuildEncrypt
    luksCryptenroller
    vim
    wget
    sbctl
    tpm2-tss
    usbutils
    android-tools
    dnsmasq
  ];

  environment.etc."screenrc".text = ''
    defscrollback 10000
  '';

  virtualisation.podman.enable = true;
  virtualisation.libvirtd.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;
  programs.virt-manager.enable = true;

  services.fwupd.enable = true;

  programs = {
    zsh.enable = true;
  };
}
