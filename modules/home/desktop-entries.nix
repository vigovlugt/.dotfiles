{ ... }:

{
  xdg.desktopEntries.config = {
    name = "Config";
    comment = "Open ~/.dotfiles in VS Code";
    exec = "sh -c \"code ~/.dotfiles\"";
    terminal = false;
    categories = [ "Utility" ];
  };
}
