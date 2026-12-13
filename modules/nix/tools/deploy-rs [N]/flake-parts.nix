{
  inputs,
  ...
}: {
  # Deploy NixOS configurations to remote machines (e.g. Raspberry Pis) over SSH
  # https://github.com/serokell/deploy-rs
  # Usage: see deploy.md

  flake-file.inputs.deploy-rs = {
    url = "github:serokell/deploy-rs";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # The deploy-rs CLI. Pinned to the same input that `lib.mkDeployNode` (deploy-rs.nix)
  # uses for the activation scripts, so the CLI and the activation can never drift apart.
  # Exposed as `.#deploy-rs`:  nix run .#deploy-rs -- .#<host> --skip-checks
  perSystem = { system, ... }: {
    packages.deploy-rs = inputs.deploy-rs.packages.${system}.deploy-rs;
  };
}
