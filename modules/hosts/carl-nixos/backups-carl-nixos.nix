{...}: {
  flake.modules.nixos.backups-carl-nixos = {
  config,
  lib,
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
        # Keepalives stop NAT/StorageBox from dropping the long-running upload
        environment.BORG_RSH = "ssh -i /home/carl/.ssh/id_ed25519 -o StrictHostKeyChecking=accept-new -o ServerAliveInterval=10 -o ServerAliveCountMax=30";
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
        home-carl-books = basicBorgJob "backups/home-carl-books" // rec {
          paths = "/home/carl/home/Books";
          exclude = map (x: paths + "/" + x) common-excludes;
        };
        home-carl-documents = basicBorgJob "backups/home-carl-Documents" // rec {
          paths = "/home/carl/home/Documents";
          exclude = map (x: paths + "/" + x) common-excludes;
        };
      };
    };

    # Retry dropped connections; checkpoints (every 10 min) let borg resume
    systemd.services = lib.mapAttrs' (name: _:
      lib.nameValuePair "borgbackup-job-${name}" {
        serviceConfig = {
          Restart = "on-failure";
          RestartSec = "60";
        };
        startLimitIntervalSec = 0;
      }) config.services.borgbackup.jobs;
  };
}
