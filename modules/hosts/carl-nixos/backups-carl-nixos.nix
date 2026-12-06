{...}: {
  flake.modules.nixos.backups-carl-nixos = {
  config,
  pkgs,
  ...
  }: {
    services.borgbackup = {
      jobs =
      let common-excludes = [
        # Large cache dirs
        ".cache"
        "*/cache2" # Firefox
        "*/Cache"
        ".config/Code/CachedData"
        ".container-diff"
        "*/venv"
        "*/.venv"
      ];
      basicBorgJob = name: {
        encryption.mode = "repokey";
        encryption.passCommand= "${pkgs.coreutils}/bin/cat ${config.age.secrets.carl_nixos_borg.path}";
        environment.BORG_RSH = "ssh -i /home/carl/.ssh/id_ed25519 -o StrictHostKeyChecking=accept-new";
        extraCreateArgs = "--verbose --stats --checkpoint-interval 600";
        extraInitArgs = "--make-parent-dirs";
        repo = "ssh://u740268@u740268.your-storagebox.de:23/./carl-nixos/${name}";
        compression = "zstd,1";
        startAt = "daily";
        user = "carl";
      };
      in {
        home-carl-music = basicBorgJob "backups/home-carl-music" // rec {
          paths = "/home/carl/home/Music";
          exclude = map (x: paths + "/" + x) common-excludes;
        };
        home-carl-pictures = basicBorgJob "backups/home-carl-pictures" // rec {
          paths = "/home/carl/home/Pictures";
          exclude = map (x: paths + "/" + x) common-excludes;
        };
      };
    };
  };
}
