{inputs, ...}: {
  flake.modules.nixos.wireless = {
    config,
    pkgs,
    ...
  }: {
    age.secrets."home_wifi" = {
      owner = "root";
      group = "root";
      mode = "400";
      file = "${inputs.secrets}/home_wifi.age";
    };
    networking.networkmanager = {
      enable = true;
      ensureProfiles = {
        environmentFiles = [config.age.secrets.home_wifi.path];
        profiles.home-wifi = {
          connection = {
            id = "home-wifi";
            type = "wifi";
            autoconnect = "true";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "$WIFI_SSID";
          };
          wifi-security = {
            key-mgmt = "wpa-psk";
            psk = "$WIFI_PSK";
          };
        };
      };
    };
  };
}
