{
  # Deploy NixOS configurations to remote machines (e.g. Raspberry Pis) over SSH
  # https://github.com/serokell/deploy-rs
  # Usage: see deploy.md

  flake-file.inputs.deploy-rs = {
    url = "github:serokell/deploy-rs";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
