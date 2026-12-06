let
  carl-carl-nixos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGyOt0kfpxsWk0MUouYfYsucWSLOm45P526SU0d40kGj";
  carl-carl-thinkpad-pw0j0jnb = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ6uxGJ1DLnFasXcRQYp7tM7UL0vVfV+5Fg7IKSxGfuu carl@carl-thinkpad-pw0j0jnb";
  carl-rpi-4b-mediaplayer = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHFr0pkh4yDvHfJMl9GpCZCsfxlf3NlOUQKF+DX5Gj0j carl@rpi-4b-mediaplayer";
  users = [carl-carl-nixos carl-carl-thinkpad-pw0j0jnb carl-rpi-4b-mediaplayer];

  carl-nixos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICwfp63tnl9rUnkYdxPYAz4q3OxPlgTgNkWfUR8U0w7X";
  carl-thinkpad-pw0j0jnb = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM4QGIaXRYtnMsva0t9MqoZlYlofQYhL6BSke9UneER7 root@carl-thinkpad-pw0j0jnb";
  rpi-4b-mediaplayer = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK9z/bP67MpCHPpgQJX1N6VsmBPqdF6/uAL5FOSNg/5y root@nixos";
  systems = [carl-nixos carl-thinkpad-pw0j0jnb rpi-4b-mediaplayer];
in {
  "example_secret.age".publicKeys = [carl-carl-nixos carl-nixos];
  "thinkpad_ssh_key.age".publicKeys = [carl-thinkpad-pw0j0jnb];
  "openrouter_api_key.age".publicKeys = [carl-carl-nixos carl-nixos];
  "home_wifi.age".publicKeys = [rpi-4b-mediaplayer carl-rpi-4b-mediaplayer carl-carl-nixos carl-nixos];
  "carl_nixos_borg.age".publicKeys = [carl-nixos carl-carl-nixos];
}
