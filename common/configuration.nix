{ pkgs, ... }:

{
  imports = [
    ../modules/nixos/base.nix
    ../modules/nixos/boot.nix
    ../modules/nixos/networking.nix
    ../modules/nixos/user.nix
    ../modules/nixos/tailscale.nix
    ../modules/nixos/syncthing.nix
    ../modules/nixos/avahi.nix
    ../modules/nixos/nvidia.nix
    ../modules/nixos/pipewire.nix
    ../modules/nixos/bluetooth.nix
    ../modules/nixos/printing.nix
    ../modules/nixos/steam.nix
    ../modules/nixos/greetd.nix
    ../modules/nixos/hyprland.nix
    ../modules/nixos/keyring.nix
    ../modules/nixos/docker.nix

    ../modules/nixos/nix-ld.nix
    ../modules/nixos/fonts.nix
    ../modules/nixos/swap.nix
    ../modules/nixos/libinput.nix
  ];

  services.udisks2.enable = true; # dolphin devices

  # Desktop-specific extra groups (merged with base user.nix groups)
  users.users.vigovlugt.extraGroups = [
    "input"
    "video"
    "docker"
    "adbusers"
    "dialout"
  ];

  environment.systemPackages = with pkgs; [
    wget
    git
    waybar
    jetbrains.idea
    cf
  ];

  system.stateVersion = "24.05";
}
