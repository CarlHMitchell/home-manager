{inputs, ...}: {
  flake.modules.homeManager.pkgs-channels = {pkgs, ...}: {
    _module.args.pkgs-unstable = import inputs.nixpkgs-unstable {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
    _module.args.pkgs-oldstable = import inputs.nixpkgs-oldstable {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };

  flake.modules.nixos.pkgs-channels = {pkgs, ...}: {
    nixpkgs.overlays = [
      (final: _prev: {
        unstable = import inputs.nixpkgs-unstable {
          inherit (final) config;
          system = pkgs.stdenv.hostPlatform.system;
        };
      })
    ];
  };

  flake.modules.systemManager.pkgs-channels = {...}: {
    nixpkgs.overlays = [
      (_final: prev: {
        unstable = import inputs.nixpkgs-unstable {
          config.allowUnfree = true;
          system = prev.stdenv.hostPlatform.system;
        };
      })
    ];
  };
}
