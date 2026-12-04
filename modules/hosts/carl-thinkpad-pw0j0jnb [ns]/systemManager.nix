{self, ...}: {
  flake.modules.systemManager.carl-thinkpad-pw0j0jnb = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = with self.modules.systemManager; [
      system-desktop
      carl-user
      memory-pressure
      ssh
      aarch64-emulation
    ];

    # system-manager prepends /run/system-manager/sw/{bin,share} (and nixpkgs'
    # security wrappers' /run/wrappers) to PATH and XDG_DATA_DIRS, both in
    # /etc/profile.d (sourced by SDDM's wayland-session) and in
    # /etc/environment.d (read by the systemd user manager). On this Kubuntu
    # host that shadows sh/bash/mount and the distro's data dirs for
    # startplasma-wayland, which then hangs silently: black screen after login
    # (2026-12-04, after the system-manager bump). Keep the Ubuntu entries
    # first and append the Nix ones, and don't touch the user manager.
    environment.etc = {
      "environment.d/10-system-manager.conf".enable = false;
      "profile.d/system-manager-path.sh".source = lib.mkForce (pkgs.writeText "system-manager-path.sh" ''
        ${lib.concatLines (lib.mapAttrsToList (k: v: ''export ${k}="${v}"'') config.environment.variables)}
        case ":$PATH:" in
          *:/run/system-manager/sw/bin:*) ;;
          *) export PATH="$PATH:/run/system-manager/sw/bin" ;;
        esac
        case ":$XDG_DATA_DIRS:" in
          *:/run/system-manager/sw/share:*) ;;
          *) export XDG_DATA_DIRS="''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}:/run/system-manager/sw/share" ;;
        esac
      '');
    };

    # userborn (run by system-manager on every boot) disables users missing from
    # the profile and rewrites sudo's member list. Refuse to build a profile that
    # would lock the admin out. See carl-user for details.
    assertions = [
      {
        assertion = config.users.users ? carl && builtins.elem "sudo" config.users.users.carl.extraGroups;
        message = "carl must be declared (module carl-user) and be in the sudo group, or userborn will lock carl out on activation/boot.";
      }
    ];
  };
}
