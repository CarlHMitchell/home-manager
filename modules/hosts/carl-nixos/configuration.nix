{self, ...}: {
  flake.modules.nixos.carl-nixos = {
    config,
    pkgs,
    lib,
    ...
  }: {
    imports = with self.modules.nixos; [
      system-desktop
      systemd-boot
      bluetooth
      carl-nixos-hardware
      carl-nixos-filesystem
      carl-nixos-services
      carl-nixos-programs
      gaming
      carl # base user module
      carl-carl-nixos # user NixOS module (factory-generated + audio group)
      carl-personal # host-specific user settings and personal profile
      virtiofsd
      aarch64-emulation
      hister
      tailscale
      appimage
      backups-carl-nixos
    ];

    networking.hostName = "carl-nixos";
    networking.networkmanager.enable = true;

    boot.kernel.sysctl."kernel.sysrq" = 1;
    boot.kernelParams = [
      "amdgpu.dcdebugmask=0x12"
    ];

    nixpkgs.config.allowUnfree = true;
    nixpkgs.overlays = [
      (final: prev: {
        # example overlay package
        # davinci-resolve = prev.callPackage ../../../packages/davinci-resolve-21/package.nix {};
      })
    ];

    nix = {
      gc.automatic = true;
      settings = {
        experimental-features = ["nix-command" "flakes"];
        auto-optimise-store = true;
        trusted-users = ["root" "carl"];
      };
    };

    environment.systemPackages = with pkgs; [
      git
      vim
      gparted
      virt-viewer
    ];

    virtualisation.spiceUSBRedirection.enable = true;

    security = {
      rtkit.enable = true;
      sudo = {
        enable = true;
        wheelNeedsPassword = false;
      };
    };

    system.stateVersion = "26.05";
  };
}
