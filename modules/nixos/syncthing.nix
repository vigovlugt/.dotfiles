{ ... }:

{
  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    user = "vigovlugt";
    group = "users";
    dataDir = "/home/vigovlugt";
    settings = {
      devices.anakin.id = "EBEMXHA-54UYAXK-B4QMEDR-Q7WIU7G-EQIZBSG-V62LVTN-262SIHH-XAVNAQW";
      folders.notes = {
        path = "/home/vigovlugt/Documents/notes";
        devices = [ "anakin" ];
      };
    };
  };
}
