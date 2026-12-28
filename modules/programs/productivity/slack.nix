# Slack (Electron) sandbox on a non-NixOS host (Ubuntu).
#
# A derivation cannot ship a setuid chrome-sandbox (the Nix build sandbox and
# the read-only store both strip it), so instead we use Chromium's unprivileged
# user-namespace sandbox. Ubuntu's AppArmor blocks that for unknown binaries
# (kernel.apparmor_restrict_unprivileged_userns=1), so install a profile that
# grants `userns` to any Nix-store Slack. The glob means it only needs
# installing once, not after every Slack update.
{...}: {
  flake.modules.homeManager.slack-sandboxed = {
    lib,
    pkgs,
    ...
  }: let
    profile = pkgs.writeText "slack-nix-apparmor" ''
      abi <abi/4.0>,
      include <tunables/global>

      profile slack-nix /nix/store/*-slack-*/lib/slack/slack flags=(unconfined) {
        userns,
        include if exists <local/slack-nix>
      }
    '';
    target = "/etc/apparmor.d/slack-nix";
  in {
    home.activation.slackApparmorProfile = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if ! /usr/bin/cmp -s ${profile} ${target}; then
        run /usr/bin/sudo install -m 644 -o root -g root ${profile} ${target}
        run /usr/bin/sudo /usr/sbin/apparmor_parser -r ${target}
      fi
    '';
  };
}
