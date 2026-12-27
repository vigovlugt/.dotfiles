{ config, pkgs, ... }:

{
  imports = [
    ../modules/nixos/sunshine.nix
  ];

  networking.hostName = "cassian";

  services.tailscale.extraSetFlags = [ "--accept-dns=false" ];

  # Disable ACPI wake-up for GPP0 and GPP8 to prevent unwanted wake-ups
  systemd.services.disable-acpi-wakeup = {
    description = "Disable ACPI wake-up for GPP0 and GPP8";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash -c 'echo GPP0 > /proc/acpi/wakeup && echo GPP8 > /proc/acpi/wakeup'";
      RemainAfterExit = true;
    };
  };

  # Keep the driver loaded so settings like the power limit stick
  hardware.nvidia.nvidiaPersistenced = true;

  # Set GPU power limit on boot and after resume
  systemd.services.nvidia-power-limit = {
    description = "Set NVIDIA GPU power limit";
    wantedBy = [ "multi-user.target" "post-resume.target" ];
    after = [ "nvidia-persistenced.service" "post-resume.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi -pl 150";
    };
  };
}
