{
  flake-file.inputs = {
    system-manager = {
      url = "github:numtide/system-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-oldstable";
    };
  };
}
