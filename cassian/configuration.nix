{ config, lib, pkgs, ... }:

{
  imports = [
    ../modules/nixos/sunshine.nix
  ];

  networking.hostName = "cassian";

  # /boot is only 96 MB and shared with Windows, so keep the initrd small and few generations
  boot.initrd.compressor = "xz";
  boot.initrd.compressorArgs = [ "--check=crc32" "--lzma2=dict=8MiB" "-9e" ];
  boot.loader.systemd-boot.configurationLimit = lib.mkForce 2;

  # There is no SSH host key (sshd is off), so decrypt secrets with the user key
  age.identityPaths = [ "/home/vigovlugt/.ssh/id_ed25519" ];

  # Memos access token "cassian-mcp", used by modules/home/mcp.nix
  age.secrets.memos-token = {
    file = ./secrets/memos-token.age;
    owner = "vigovlugt";
  };
  # The account's only API key, the same one as on anakin
  age.secrets.dawarich-api-key = {
    file = ./secrets/dawarich-api-key.age;
    owner = "vigovlugt";
  };
  # Karakeep API key "cassian-mcp", used by modules/home/karakeep.nix
  age.secrets.karakeep-api-key = {
    file = ./secrets/karakeep-api-key.age;
    owner = "vigovlugt";
  };
  # Home Assistant long-lived access token "cassian-mcp", used by modules/home/mcp.nix
  age.secrets.home-assistant-token = {
    file = ./secrets/home-assistant-token.age;
    owner = "vigovlugt";
  };
  # The account's only API token, the same one as on anakin, used by modules/home/paperless.nix
  age.secrets.paperless-token = {
    file = ./secrets/paperless-token.age;
    owner = "vigovlugt";
  };
  # The password from anakin's radicale-users.age, used by modules/home/radicale.nix
  age.secrets.radicale-password = {
    file = ./secrets/radicale-password.age;
    owner = "vigovlugt";
  };
  # Used by modules/home/miniflux.nix
  age.secrets.miniflux-api-key = {
    file = ./secrets/miniflux-api-key.age;
    owner = "vigovlugt";
  };
  # Used by modules/home/immich.nix
  age.secrets.immich-api-key = {
    file = ./secrets/immich-api-key.age;
    owner = "vigovlugt";
  };
  # Used by modules/home/opencloud.nix
  age.secrets.opencloud-token = {
    file = ./secrets/opencloud-token.age;
    owner = "vigovlugt";
  };
  # OAuth client and refresh token, the same ones as on anakin, used by modules/home/gmail.nix
  age.secrets.gmail-oauth = {
    file = ./secrets/gmail-oauth.json.age;
    owner = "vigovlugt";
  };
  # Password of vigo@vigovlugt.com, the same one as on anakin, used by modules/home/mxroute.nix
  age.secrets.mxroute-password = {
    file = ./secrets/mxroute-password.age;
    owner = "vigovlugt";
  };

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
