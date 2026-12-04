{inputs, ...}: {
  # See deploy.md at the repo root
  flake.deploy.nodes = inputs.self.lib.mkDeployNode "aarch64-linux" "rpi-4b-mediaplayer" {};
}
