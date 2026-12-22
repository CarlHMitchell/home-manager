{...}: {
  flake.modules.homeManager.zotero = {
    config,
    lib,
    pkgs,
    ...
  }: {
    home.packages = with pkgs; [
      # zotero # Commented out until Zotero 11 lands with updated Firefox engine bundled
    ];
  };
}
