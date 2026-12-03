{
  flake.modules.nixos.ssh = {
    services.openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "prohibit-password";
      };
    };
  };

  flake.modules.homeManager.ssh = {pkgs, ...}: {
    programs.ssh = {
      enable = true;
      package = pkgs.openssh;
    };
  };

  flake.modules.systemManager.ssh = {
    config,
    lib,
    ...
  }: let
    cfg = config.services.openssh;
  in {
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        # PermitRootLogin = "prohibit-password";
        # UsePAM = false; # May be needed if logins break
      };
    };

    # system-manager's openssh module used /usr/sbin/sshd instead of its own
    # sshd in the Nix store as of nixpkgs 2026-12-03 while I was still on 26.05
    systemd.services."ssh-system-manager".serviceConfig = {
      ExecStartPre = lib.mkForce "${lib.getExe' cfg.package "sshd"} -t";
      ExecStart = lib.mkForce "${lib.getExe' cfg.package "sshd"} -D $SSHD_OPTS";
    };

    systemd.tmpfiles.settings."sshd-privsep"."/var/empty"."d" = {
      user = "root";
      group = "root";
      mode = "755";
    };
  };
}
