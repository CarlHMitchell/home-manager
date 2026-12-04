{
  # Lets an x86_64 host build aarch64-linux closures (e.g. the Raspberry Pi) via QEMU user emulation
  flake.modules.nixos.aarch64-emulation = {
    boot.binfmt.emulatedSystems = ["aarch64-linux"];
    nix.settings.extra-platforms = ["aarch64-linux"];
  };

  # On Ubuntu the binfmt_misc handler comes from apt, not Nix:
  #   sudo apt install qemu-user-static binfmt-support
  # (registers /proc/sys/fs/binfmt_misc/qemu-aarch64 with the F flag, so it also works inside the Nix sandbox).
  # This module tells the Nix daemon it may build for aarch64-linux.
  #
  # NOTE: enabling `nix` in system-manager makes it own /etc/nix/nix.conf (replaceExisting).
  # The values below mirror the KTMR-managed file as of 2026-12 (nixpkgs' defaults add root and cache.nixos.org); keep them in sync with it.
  flake.modules.systemManager.aarch64-emulation = {...}: {
    nix.enable = true;
    nix.settings = {
      extra-platforms = ["aarch64-linux"];
      build-users-group = "nixbld";
      substituters = [
        "https://nix-cache.corp.ktdev.io"
      ];
      trusted-public-keys = [
        "nix-cache.corp.ktdev.io:/xiDfugzrYzUtdUEIvdYBHy48O0169WYHYb/zMdWgLA="
      ];
      trusted-users = ["carl"];
      allowed-users = ["*"];
      experimental-features = ["nix-command" "flakes"];
      sandbox = false;
    };
  };
}
