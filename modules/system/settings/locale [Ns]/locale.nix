{
  flake.modules.generic.locale = {
    time.timeZone = "America/New_York";

    i18n.defaultLocale = "en_US.UTF-8";
    # Plasma uses this locale for LC_TIME; it must also be in the locale archive.
    i18n.extraLocales = ["en_SE.UTF-8/UTF-8"];
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_DK.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_DK.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_DK.UTF-8";
    };
  };
}
