{ lib, pkgs, ... }:

{
  # Start Claude Code sessions on anakin from claude.ai/code or the Claude app
  systemd.services.claude-remote-control = {
    description = "Claude Code Remote Control server";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    # Give sessions the normal PATH (sudo, git, nix, etc.)
    environment.PATH = lib.mkForce "/run/wrappers/bin:/etc/profiles/per-user/vigovlugt/bin:/run/current-system/sw/bin";

    serviceConfig = {
      User = "vigovlugt";
      WorkingDirectory = "/home/vigovlugt/claude";
      # --spawn worktree would need this directory to be a git repository
      ExecStart = "${pkgs.claude-code}/bin/claude remote-control --name anakin --spawn same-dir --permission-mode auto";
      Restart = "always";
      RestartSec = 10;
    };
  };
}
