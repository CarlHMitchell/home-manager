# orca-slicer
{...}: {
  flake.modules.homeManager.threeDimensionalPrinting = {pkgs-unstable, pkgs, ...}: {
    home.packages = (with pkgs; [
    ])
    ++ (with pkgs-unstable; [
      orca-slicer
    ]);
  };
}
