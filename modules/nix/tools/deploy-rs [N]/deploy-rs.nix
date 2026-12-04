{
  inputs,
  lib,
  ...
}: {
  # `flake.deploy` is read by the deploy-rs CLI. Declared here so that nodes defined in
  # several host modules merge instead of conflicting.
  options.flake.deploy.nodes = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = {};
  };

  # mkDeployNode "<target system>" "<nixosConfigurations name>" { overrides }
  config.flake.lib.mkDeployNode = system: name: overrides: {
    ${name} =
      {
        hostname = name; # resolved via Tailscale MagicDNS / mDNS
        sshUser = "carl"; # SSH in as carl...
        user = "root"; # ...and activate as root (through passwordless sudo)
        interactiveSudo = false;
        remoteBuild = false; # build on the deploying machine (cross-built via binfmt/QEMU)
        profiles.system.path =
          inputs.deploy-rs.lib.${system}.activate.nixos
          inputs.self.nixosConfigurations.${name};
      }
      // overrides;
  };
}
