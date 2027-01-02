{ pkgs, ... }:

{
  imports = [
    ../modules/nixos/base.nix
    ../modules/nixos/boot.nix
    ../modules/nixos/networking.nix
    ../modules/nixos/user.nix
    ../modules/nixos/tailscale.nix
    ../modules/nixos/avahi.nix
    ../modules/nixos/openssh.nix
    ./services/caddy.nix
    ./services/home-assistant.nix
    ./services/opencloud.nix
    ./services/postgresql.nix
    ./services/miniflux.nix
    ./services/karakeep.nix
    ./services/immich.nix
    ./services/paperless.nix
    ./services/syncthing.nix
    ./services/restic.nix
    ./services/galactus.nix
    ./services/dawarich.nix
    ./services/gatus.nix
    ./services/heartbeat.nix
    ./services/koito.nix
    ./services/multi-scrobbler.nix
    ./services/radicale.nix
    ./services/vdirsyncer.nix
    ./services/memos.nix
    ./services/claude-remote-control.nix
    ./services/mcp.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "anakin";

  # Post-quantum age key, not in the repo (backup in Bitwarden)
  age.identityPaths = [ "/etc/age/key.txt" ];

  services.getty.autologinUser = "vigovlugt";

  hardware.graphics.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    wget
    restic
    gdu
    opencode
  ];

  users.users.vigovlugt.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMMoSFdoJdNFgDvjxrlGZW+oi8mOZA++9g4wI3t8oTPJ cassian"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEIaa6XTYpOph1E1NW+NAvdzhUdRwCdELQCOX7HbSfoV r2d2"
  ];
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMMoSFdoJdNFgDvjxrlGZW+oi8mOZA++9g4wI3t8oTPJ cassian"
  ];

  system.stateVersion = "25.05";
}
